// The QSA kernels (qsa_keys, qsa_score, qsa_select, attn_qsa) against the CPU operations of qsa.hpp: runs of
// one to four tokens over 76 positions with a budget of four blocks, so tokens select from position 19 on. The
// cells are compared exactly, from the GPU's own scores; while no token of a run selects, attn_qsa's partials
// equal attn_g8's bit for bit. Then blocks with equal scores, and a selection over three chunks of 128 blocks.
#include "reference/base/ops.hpp"
#include "reference/qsa.hpp"
#include "runner/kernel.hpp"
#include "core/test_support.hpp"
#include "ze/batch.hpp"

#include <bit>
#include <cmath>
#include <cstring>
#include <deque>
#include <random>

namespace {
using namespace zero;
constexpr uint32_t W=128, H=4, P=4, budget=4, rope=64, positions=76, most=positions/P;
constexpr uint32_t kv=2, heads=16, d=256, segments=32, row=1+budget*P+P-1, partial=heads*segments*(d+2);
constexpr float epsilon=1e-6f, base=1e7f;
const Qwen4QsaShape shape{H,W,P,budget,rope,base,epsilon};

void close(const std::string& what, std::span<const float> got, std::span<const float> want, double tolerance) {
  double largest=0, scale=1;
  for (size_t i=0;i<want.size();++i) {
    largest=std::max(largest,std::abs(double(got[i])-want[i]));
    scale=std::max(scale,std::abs(double(want[i])));
  }
  test_require(largest<=tolerance*scale,what+": differs by "+std::to_string(largest));
}
template<class T> ZeBuffer upload(ZeContext& context, const std::vector<T>& values) {
  auto buffer=test_value(ZeBuffer::create(context,values.size()*sizeof(T)));
  std::memcpy(buffer.mapped(),values.data(),values.size()*sizeof(T));
  return buffer;
}
ZeBuffer zeros(ZeContext& context, size_t bytes) {
  auto buffer=test_value(ZeBuffer::create(context,bytes));
  std::memset(buffer.mapped(),0,bytes);
  return buffer;
}
// Run entry {position, tokens, epsilon, base}, then one entry per token.
void steps(ZeBuffer& step, uint32_t position, uint32_t tokens) {
  auto* s=step.data<uint32_t>();
  for (uint32_t t=0;t<=tokens;++t) {
    s[t*4]=position+(t?t-1:0);
    s[t*4+1]=t?1:tokens;
    s[t*4+2]=std::bit_cast<uint32_t>(epsilon);
    s[t*4+3]=std::bit_cast<uint32_t>(base);
  }
}

// Exercise all final radix bins with both an exact cut and a tie across
// chunks. The 511 larger blocks leave one slot for the first cutoff key.
void rank_boundaries(ZeContext& ctx, ZeKernel& selector) {
  constexpr uint32_t bins=256, rows=2*bins, keep=512, count=keep+2, stride=keep*P+P;
  constexpr uint32_t guard=0xcacacaca;
  const Qwen4QsaShape rank_shape{H,W,P,keep,rope,base,epsilon};
  std::vector<uint32_t> entries(rows*4), expected(rows*stride+32,guard);
  std::vector<float> scores(rows*count,2.f);
  for (uint32_t t=0;t<rows;++t) {
    const uint32_t position=count*P-1+t%P;
    entries[4*t]=position;
    auto values=std::span(scores).subspan(t*count,count);
    values[0]=std::bit_cast<float>(0x3f800000u+t%bins);
    values[count-2]=t<bins?0.f:values[0];
    values.back()=0.f;
    const auto selected=test_value(qwen4_qsa_cells(values,position,rank_shape));
    expected[t*stride]=uint32_t(selected.size());
    std::copy(selected.begin(),selected.end(),expected.data()+t*stride+1);
  }
  auto x=upload(ctx,scores), s=upload(ctx,entries);
  auto y=upload(ctx,std::vector<uint32_t>(expected.size(),guard));
  auto batch=test_value(ZeBatch::create(ctx,1));
  test_ok(batch.add("qsa_select",selector,{rows,1,1},{128,1,1},
      {x,y,s,ZeArg::u32(keep),ZeArg::u32(count),ZeArg::u32(stride)}));
  test_ok(batch.prepare());
  test_ok(batch.run());
  test_require(std::equal(expected.begin(),expected.end(),y.data<uint32_t>()),
               "QSA rank, tie order, tail or guard changed at a radix boundary");
}
// One token's attention output from attn_qsa's partials, joined as attn_merge does (without its gate).
std::vector<float> merged(const float* partials) {
  std::vector<float> out(size_t(heads)*d);
  for (uint32_t h=0;h<heads;++h) {
    const float* at=partials+size_t(h)*segments*(d+2);
    float peak=-INFINITY;
    for (uint32_t s=0;s<segments;++s) peak=std::max(peak,at[s*(d+2)+d]);
    double total=0;
    std::vector<double> sums(d);
    for (uint32_t s=0;s<segments;++s) {
      const float* segment=at+s*(d+2);
      if (segment[d]==-INFINITY) continue;
      const double scale=std::exp(double(segment[d])-peak);
      total+=scale*segment[d+1];
      for (uint32_t c=0;c<d;++c) sums[c]+=scale*segment[c];
    }
    for (uint32_t c=0;c<d;++c) out[h*d+c]=float(sums[c]/total);
  }
  return out;
}

// Every selection and attention check with one selector: prompts run qsa_select, one-token decode qsa_select_decode.
void check(ZeContext& ctx, const std::string& directory, const char* selector) {
  ZeContext* const context=&ctx;
  auto keys_kernel=test_value(Qwen4ZeKernel::load(*context,directory,"qsa_keys"));
  auto score_kernel=test_value(Qwen4ZeKernel::load(*context,directory,"qsa_score"));
  auto select_kernel=test_value(Qwen4ZeKernel::load(*context,directory,selector));
  rank_boundaries(*context,select_kernel.kernel);
  auto attend_kernel=test_value(Qwen4ZeKernel::load(*context,directory,"attn_qsa"));
  auto plain_kernel=test_value(Qwen4ZeKernel::load(*context,directory,"attn_g8"));
  std::mt19937 rng(5);
  const auto noise=[&](size_t n, float low, float high) {
    std::vector<float> v(n);
    for (float& x:v) x=low+(high-low)*float(rng()%10001)/10000.f;
    return v;
  };
  const auto q_norm=noise(W,.5f,1.5f), k_norm=noise(W,.5f,1.5f);
  const auto cache_keys=noise(size_t(positions)*kv*d,-1,1), cache_values=noise(size_t(positions)*kv*d,-1,1);
  auto qn=upload(*context,q_norm), kn=upload(*context,k_norm), ck=upload(*context,cache_keys),
       cv=upload(*context,cache_values);
  auto q=zeros(*context,4*H*W*4), k=zeros(*context,4*W*4), keys=zeros(*context,positions*W*4),
       pooled=zeros(*context,most*W*4), step=zeros(*context,5*16), scores=zeros(*context,4*most*4),
       cells=zeros(*context,4*row*4), aq=zeros(*context,4*heads*d*4), partials=zeros(*context,4*partial*4),
       plain=zeros(*context,4*partial*4);
  const auto u=ZeArg::u32;
  // One batch per run length m; the score and selection pair alone for the equal-score check.
  std::deque<ZeBatch> runs;
  for (uint32_t m=1;m<=4;++m) {
    auto& batch=runs.emplace_back(test_value(ZeBatch::create(*context,8)));
    test_ok(batch.add("qsa_keys",keys_kernel.kernel,{m,1,1},{128,1,1},{q,k,keys,pooled,qn,kn,step,u(rope),u(budget)}));
    test_ok(batch.add("qsa_score",score_kernel.kernel,{2,1,m},{128,1,1},
        {q,pooled,scores,ZeArg(step,16),u(budget),u(most)}));
    test_ok(batch.add("qsa_select",select_kernel.kernel,{m,1,1},{128,1,1},
        {scores,cells,ZeArg(step,16),u(budget),u(most),u(row)}));
    test_ok(batch.add("attn_qsa",attend_kernel.kernel,{kv,m,segments},{128,1,1},{aq,partials,ck,cv,cells,u(row),u(kv)}));
    test_ok(batch.add("attn_g8",plain_kernel.kernel,{kv,m,segments},{128,1,1},{aq,plain,ck,cv,ZeArg(step,16),u(kv)}));
    test_ok(batch.prepare());
  }
  auto ranking=test_value(ZeBatch::create(*context,4));
  test_ok(ranking.add("qsa_score",score_kernel.kernel,{2,1,1},{128,1,1},{q,pooled,scores,ZeArg(step,16),u(budget),u(most)}));
  test_ok(ranking.add("qsa_select",select_kernel.kernel,{1,1,1},{128,1,1},
      {scores,cells,ZeArg(step,16),u(budget),u(most),u(row)}));
  test_ok(ranking.prepare());

  std::vector<float> raw_keys, pooled_keys;
  const uint32_t lengths[]{1,4,3,2,1,1,4,2,3};
  uint32_t position=0, selected=0;
  for (size_t run=0;position<positions;++run) {
    const uint32_t m=std::min(lengths[run%std::size(lengths)],positions-position);
    const auto query=noise(m*H*W,-1,1), key=noise(m*W,-1,1), attention=noise(size_t(m)*heads*d,-1,1);
    std::memcpy(q.mapped(),query.data(),query.size()*4);
    std::memcpy(k.mapped(),key.data(),key.size()*4);
    std::memcpy(aq.mapped(),attention.data(),attention.size()*4);
    std::memset(partials.mapped(),0,4*partial*4);
    std::memset(plain.mapped(),0,4*partial*4);
    steps(step,position,m);
    test_ok(runs[m-1].run());
    bool any=false;
    for (uint32_t t=0;t<m;++t) {
      const uint32_t p=position+t;
      const std::string at=" at position "+std::to_string(p);
      raw_keys.insert(raw_keys.end(),key.begin()+t*W,key.begin()+(t+1)*W);
      test_require(std::memcmp(keys.data<float>()+size_t(p)*W,key.data()+t*W,W*4)==0,"raw key"+at);
      if ((p+1)%P==0) {
        std::vector<float> want(W);
        test_ok(qwen4_qsa_pool(std::span<const float>(raw_keys).subspan(size_t(p+1-P)*W,P*W),k_norm,p+1-P,shape,want));
        pooled_keys.insert(pooled_keys.end(),want.begin(),want.end());
        close("pooled key"+at,{pooled.data<float>()+size_t(p/P)*W,W},want,1e-5);
      }
      std::vector<uint32_t> list;
      if (qwen4_qsa_selects(p,shape)) {
        std::vector<float> want(query.begin()+t*H*W,query.begin()+(t+1)*H*W);
        test_ok(qwen4_qsa_query(want,q_norm,p,shape));
        close("query"+at,{q.data<float>()+size_t(t)*H*W,H*W},want,1e-5);
        any=true;
        ++selected;
        const uint32_t visible=(p+1)/P;
        std::vector<float> expected(visible);
        test_ok(qwen4_qsa_scores(want,std::span<const float>(pooled_keys).first(size_t(visible)*W),shape,expected));
        const std::span<const float> got(scores.data<float>()+size_t(t)*most,visible);
        close("scores"+at,got,expected,1e-5);
        list=test_value(qwen4_qsa_cells(got,p,shape));
      } else {
        list=test_value(qwen4_qsa_cells({},p,shape));
      }
      const uint32_t* cell=cells.data<uint32_t>()+size_t(t)*row;
      test_require(cell[0]==list.size() && std::equal(list.begin(),list.end(),cell+1),"cells"+at);
      // Attention over the listed cells.
      std::vector<float> gathered_keys, gathered_values, out(size_t(heads)*d);
      for (const uint32_t c:list) {
        gathered_keys.insert(gathered_keys.end(),cache_keys.begin()+c*kv*d,cache_keys.begin()+(c+1)*kv*d);
        gathered_values.insert(gathered_values.end(),cache_values.begin()+c*kv*d,cache_values.begin()+(c+1)*kv*d);
      }
      test_ok(ref_attend(std::span<const float>(attention).subspan(size_t(t)*heads*d,heads*d),gathered_keys,
          gathered_values,heads,kv,d,out));
      close("attention"+at,merged(partials.data<float>()+size_t(t)*partial),out,2e-4);
    }
    if (!any)
      test_require(std::memcmp(partials.mapped(),plain.mapped(),size_t(m)*partial*4)==0,
          "attn_qsa over every cell equals attn_g8 at position "+std::to_string(position));
    position+=m;
  }
  test_require(selected>40,"most tokens select");

  // Equal scores: blocks 2, 5, 7, 9 and 11 share the best key; with four kept the lowest four win.
  const uint32_t p=59, visible=(p+1)/P;
  const auto strong=noise(W,0,1), weak=noise(W,-1,0), query=noise(H*W,0,1);
  for (uint32_t b=0;b<visible;++b) {
    const bool best=b==2 || b==5 || b==7 || b==9 || b==11;
    std::memcpy(pooled.data<float>()+size_t(b)*W,(best?strong:weak).data(),W*4);
  }
  std::memcpy(q.mapped(),query.data(),query.size()*4);
  steps(step,p,1);
  test_ok(ranking.run());
  const float* got=scores.data<float>();
  test_require(got[2]==got[5] && got[2]==got[11] && got[2]>got[0],"equal keys score equally");
  const auto list=test_value(qwen4_qsa_cells({got,visible},p,shape));
  std::vector<uint32_t> want;
  for (const uint32_t b:{2u,5u,7u,9u})
    for (uint32_t m=0;m<P;++m) want.push_back(b*P+m);
  test_require(list==want,"the CPU keeps the lowest of equal blocks");
  const uint32_t* cell=cells.data<uint32_t>();
  test_require(cell[0]==want.size() && std::equal(want.begin(),want.end(),cell+1),"the GPU keeps the lowest of equal blocks");

  // qsa_select alone over 300 blocks, three chunks of 128: the equal keys at the cut straddle chunk boundaries
  // (sevens with 45 kept, the 1.6 group with 70), so the counts carry across chunks. A NaN and a -0 count as 0.
  const uint32_t far=1201, many=(far+1)/P;
  std::vector<float> spread(many);
  for (uint32_t b=0;b<many;++b) spread[b]=b%10==3 ? 9.f : b%10==7 ? 7.f : float(b%17)*.1f;
  spread[200]=NAN;
  spread[201]=-0.f;
  auto far_scores=upload(*context,spread);
  steps(step,far,1);
  for (const uint32_t keep:{45u,70u}) {
    const Qwen4QsaShape wide{H,W,P,keep,rope,base,epsilon};
    const uint32_t width=1+keep*P+P-1;
    auto far_cells=zeros(*context,width*4);
    auto select=test_value(ZeBatch::create(*context,1));
    test_ok(select.add("qsa_select",select_kernel.kernel,{1,1,1},{128,1,1},
        {far_scores,far_cells,ZeArg(step,16),u(keep),u(many),u(width)}));
    test_ok(select.prepare());
    test_ok(select.run());
    const auto expected=test_value(qwen4_qsa_cells(spread,far,wide));
    const uint32_t* got_cells=far_cells.data<uint32_t>();
    test_require(expected.size()==keep*P+2 && got_cells[0]==expected.size() &&
        std::equal(expected.begin(),expected.end(),got_cells+1),"cells over three chunks, "+std::to_string(keep)+" kept");
  }
  // Each work-item sees long equal-digit runs, interrupted by another digit
  // and by keys outside the active radix prefix.
  constexpr uint32_t runs_position=8193, runs_count=(runs_position+1)/P;
  std::vector<float> run_scores(runs_count);
  for (uint32_t b=0;b<runs_count;++b)
    run_scores[b]=b/128%8==6 ? 0.125f : (b%13==0 ? 2.f : 1.f);
  run_scores[128]=NAN;
  run_scores[257]=-0.f;
  auto runs_input=upload(*context,run_scores);
  steps(step,runs_position,1);
  const Qwen4QsaShape runs_shape{H,W,P,70,rope,base,epsilon};
  const uint32_t runs_width=1+70*P+P-1;
  auto runs_cells=zeros(*context,runs_width*4);
  auto runs_batch=test_value(ZeBatch::create(*context,1));
  test_ok(runs_batch.add("qsa_select",select_kernel.kernel,{1,1,1},{128,1,1},
      {runs_input,runs_cells,ZeArg(step,16),u(70),u(runs_count),u(runs_width)}));
  test_ok(runs_batch.prepare());
  test_ok(runs_batch.run());
  const auto runs_expected=test_value(qwen4_qsa_cells(run_scores,runs_position,runs_shape));
  const uint32_t* runs_got=runs_cells.data<uint32_t>();
  test_require(runs_got[0]==runs_expected.size() &&
      std::equal(runs_expected.begin(),runs_expected.end(),runs_got+1),"radix runs preserve ordered cells");
}
}

int main(int argc, char** argv) {
  test_require(argc==2,"usage: qwen4_ze_qsa_test KERNEL_DIR");
  auto context=test_value(ZeContext::create());
  for (const char* selector:{"qsa_select","qsa_select_decode"}) check(*context,argv[1],selector);
}

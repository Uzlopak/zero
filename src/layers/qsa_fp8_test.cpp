// The indexer's E4M3 kernels (qsa_keys_e4m3, qsa_score_e4m3) against the CPU codec and operations
// (kv_nvfp4.hpp, qsa.hpp). Scores: every E4M3 byte but the NaNs decoded as pooled keys, and scored
// with float queries. Keys: runs of one to four tokens over 76 positions, as the FP32 test: the raw key exact; the
// query and the pooled key within one E4M3 step of the CPU's (the GPU's float math differs from the CPU's in the last
// bits, which can flip a rounding), nearly all identical; then the GPU's scores over its own stored query and keys.
#include "layers/attn.hpp"
#include "reference/kv_nvfp4.hpp"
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
constexpr float epsilon=1e-6f, base=1e7f;
const Qwen4QsaShape shape{H,W,P,budget,rope,base,epsilon};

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
void close(const std::string& what, std::span<const float> got, std::span<const float> want, double tolerance) {
  double largest=0, scale=1;
  for (size_t i=0;i<want.size();++i) {
    largest=std::max(largest,std::abs(double(got[i])-want[i]));
    scale=std::max(scale,std::abs(double(want[i])));
  }
  test_require(largest<=tolerance*scale,what+": differs by "+std::to_string(largest));
}
// A stored value against the CPU's: the same E4M3 code, or a neighbour of it. Counts the ones that differ.
void neighbours(const std::string& what, float got, float want, uint32_t& differing) {
  const uint8_t a=qwen4_e4m3_encode(got), b=qwen4_e4m3_encode(want);
  test_require(qwen4_e4m3_round(got)==got,what+": not an E4M3 value");
  const bool zero=(a&0x7F)==0 || (b&0x7F)==0;
  test_require(std::abs(int(a&0x7F)-int(b&0x7F))<=1 && (zero || (a&0x80)==(b&0x80)),
      what+": more than a step from the CPU's");
  differing+=a!=b;
}
}

int main(int argc, char** argv) {
  test_require(argc==2,"usage: qwen4_ze_qsa_fp8_test KERNEL_DIR");
  auto context=test_value(ZeContext::create());
  auto keys_kernel=test_value(Qwen4ZeKernel::load(*context,argv[1],qwen4_kv_kernel("qsa_keys",true).c_str()));
  auto score_kernel=test_value(Qwen4ZeKernel::load(*context,argv[1],qwen4_kv_kernel("qsa_score",true).c_str()));
  std::mt19937 rng(11);
  const auto noise=[&](size_t n, float low, float high) {
    std::vector<float> v(n);
    for (float& x:v) x=low+(high-low)*float(rng()%10001)/10000.f;
    return v;
  };
  const auto u=ZeArg::u32;

  // Decoding, window w of eight: every dimension i holds code 16 w + i % 16, negative in every other run of 16
  // dimensions (the NaN code 0x7F swapped for 0x7E), the second block the first's bytes reversed. A window's scores
  // are dominated by its own magnitudes, so the subnormals (window 0) and each exponent are checked on their own.
  for (uint32_t window=0;window<8;++window) {
    std::vector<uint8_t> bytes(2*W);
    std::vector<float> decoded(2*W);
    for (uint32_t i=0;i<W;++i) {
      const uint32_t code=16*window+i%16;
      bytes[i]=uint8_t((code==0x7F?0x7E:code)|((i/16)%2?0x80:0));
    }
    for (uint32_t i=0;i<W;++i) bytes[W+i]=bytes[W-1-i];
    for (uint32_t i=0;i<2*W;++i) decoded[i]=qwen4_e4m3(bytes[i]);
    auto pooled=upload(*context,bytes);
    auto step=zeros(*context,32), scores=zeros(*context,2*4);
    const auto query=noise(H*W,-1,1);
    auto q=upload(*context,query);
    steps(step,7,1);   // position 7 sees 2 blocks, more than the 1 kept
    auto batch=test_value(ZeBatch::create(*context,2));
    test_ok(batch.add("qsa_score_e4m3",score_kernel.kernel,{1,1,1},{128,1,1},
        {q,pooled,scores,ZeArg(step,16),u(1),u(2)}));
    test_ok(batch.prepare());
    test_ok(batch.run());
    std::vector<float> want(2);
    test_ok(qwen4_qsa_scores(query,decoded,shape,want));
    test_require(want[0]!=0 || want[1]!=0,"the window scores something");
    close("scores of E4M3 window "+std::to_string(window),{scores.data<float>(),2},want,1e-5);
  }

  // Keys. Two dimensions carry norm weights that take their values past E4M3's 448, where it saturates.
  auto q_norm=upload(*context,noise(W,.5f,1.5f)), k_norm=upload(*context,noise(W,.5f,1.5f));
  for (auto* weights:{q_norm.data<float>(),k_norm.data<float>()}) weights[0]=weights[1]=3000.f;
  const auto q_weights=std::span<const float>(q_norm.data<float>(),W), k_weights=std::span<const float>(k_norm.data<float>(),W);
  auto q=zeros(*context,4*H*W*4), k=zeros(*context,4*W*4), keys=zeros(*context,positions*W*4),
       pooled=zeros(*context,most*W), step=zeros(*context,5*16), scores=zeros(*context,4*most*4);
  std::deque<ZeBatch> runs;
  for (uint32_t m=1;m<=4;++m) {
    auto& batch=runs.emplace_back(test_value(ZeBatch::create(*context,4)));
    test_ok(batch.add("qsa_keys_e4m3",keys_kernel.kernel,{m,1,1},{128,1,1},
        {q,k,keys,pooled,q_norm,k_norm,step,u(rope),u(budget)}));
    test_ok(batch.add("qsa_score_e4m3",score_kernel.kernel,{2,1,m},{128,1,1},
        {q,pooled,scores,ZeArg(step,16),u(budget),u(most)}));
    test_ok(batch.prepare());
  }
  std::vector<float> raw_keys;
  const uint32_t lengths[]{1,4,3,2,1,1,4,2,3};
  uint32_t position=0, selected=0, compared=0, differing=0, saturated=0;
  for (size_t run=0;position<positions;++run) {
    const uint32_t m=std::min(lengths[run%std::size(lengths)],positions-position);
    const auto query=noise(m*H*W,-1,1), key=noise(m*W,-1,1);
    std::memcpy(q.mapped(),query.data(),query.size()*4);
    std::memcpy(k.mapped(),key.data(),key.size()*4);
    steps(step,position,m);
    test_ok(runs[m-1].run());
    for (uint32_t t=0;t<m;++t) {
      const uint32_t p=position+t;
      const std::string at=" at position "+std::to_string(p);
      raw_keys.insert(raw_keys.end(),key.begin()+t*W,key.begin()+(t+1)*W);
      test_require(std::memcmp(keys.data<float>()+size_t(p)*W,key.data()+t*W,W*4)==0,"raw key"+at);
      if ((p+1)%P==0) {
        std::vector<float> want(W);
        test_ok(qwen4_qsa_pool(std::span<const float>(raw_keys).subspan(size_t(p+1-P)*W,P*W),k_weights,p+1-P,shape,want));
        for (uint32_t i=0;i<W;++i) {
          const uint8_t byte=pooled.data<uint8_t>()[size_t(p/P)*W+i];
          neighbours("pooled key"+at,qwen4_e4m3(byte),want[i],differing);
          ++compared;
        }
      }
      if (!qwen4_qsa_selects(p,shape)) continue;
      ++selected;
      std::vector<float> want(query.begin()+t*H*W,query.begin()+(t+1)*H*W);
      test_ok(qwen4_qsa_query(want,q_weights,p,shape));
      for (uint32_t i=0;i<H*W;++i) {
        neighbours("query"+at,q.data<float>()[size_t(t)*H*W+i],want[i],differing);
        saturated+=std::abs(q.data<float>()[size_t(t)*H*W+i])==448.f;
        ++compared;
      }
      // The scores of the stored query over the stored keys, as the CPU scores them.
      const uint32_t visible=(p+1)/P;
      std::vector<float> stored(size_t(visible)*W), expected(visible);
      for (size_t i=0;i<stored.size();++i) stored[i]=qwen4_e4m3(pooled.data<uint8_t>()[i]);
      test_ok(qwen4_qsa_scores({q.data<float>()+size_t(t)*H*W,H*W},stored,shape,expected));
      close("scores"+at,{scores.data<float>()+size_t(t)*most,visible},expected,1e-5);
    }
    // The first run sees no whole block: nothing is scored.
    if (!run)
      for (size_t i=0;i<4*most;++i) test_require(scores.data<float>()[i]==0,"a score was written without a block");
    position+=m;
  }
  test_require(selected>40,"most tokens select");
  test_require(saturated>0,"no query value saturated");
  test_require(differing*200<=compared,"at most one value in 200 rounds differently from the CPU: "+
      std::to_string(differing)+" of "+std::to_string(compared));
  return 0;
}

// Compare contiguous and split KV, or two split kernels on the same logical rows.
#include "layers/attn_policy.hpp"
#include "layers/split_kv.hpp"
#include <bit>
#include <chrono>
#include <cmath>
#include <fstream>
#include <iostream>

namespace zero {
namespace {
constexpr uint32_t kv=2, heads=kv*8, stride=kv*qwen4_kv_row_bytes(true);
constexpr uint32_t runs=qwen4_attn_segments, blocks=512, rounds=24;

template<class Check>
[[nodiscard]] Status measure(ZeBatch& a,ZeBatch& b,const Check& check,std::string_view mode,uint32_t repeats,std::ofstream& raw) {
  ZERO_CHECK(a.prepare());
  ZERO_CHECK(b.prepare());
  ZERO_CHECK(a.run());
  ZERO_CHECK(b.run());
  ZERO_CHECK(check());
  std::array<double,rounds> baseline{},trial{},ratio{};
  raw<<"variant,round,first,replays,baseline_us,trial_us\n";
  for (uint32_t i=0;i<rounds+4;++i) {
    double times[2]{};
    for (uint32_t arm:{i&1,1-(i&1)}) {
      const auto start=std::chrono::steady_clock::now();
      ZERO_CHECK((arm?b:a).run());
      times[arm]=std::chrono::duration<double,std::micro>(std::chrono::steady_clock::now()-start).count()/repeats;
      if (!(times[arm]>0) || !std::isfinite(times[arm])) return failure("invalid sample");
    }
    if (i<4) continue;
    const auto sample=i-4;
    baseline[sample]=times[0];
    trial[sample]=times[1];
    ratio[sample]=times[0]/times[1];
    raw<<mode<<','<<sample<<','<<(i&1?"trial":"baseline")<<','<<repeats<<','<<times[0]<<','<<times[1]<<'\n';
  }
  ZERO_CHECK(check());
  raw.close();
  if (!raw) return failure("incomplete sample file");
  for (auto* values:{&baseline,&trial,&ratio}) std::ranges::sort(*values);
  const auto median=[](const auto& sorted) {return (sorted[rounds/2-1]+sorted[rounds/2])/2;};
  const bool faster=ratio[rounds/4]>=1.02, slower=ratio[3*rounds/4]<=1/1.02;
  std::cout<<"CORRECTNESS: pass\nBASELINE_US: "<<median(baseline)<<"\nTRIAL_US: "<<median(trial)
           <<"\nTIMER: paired unprofiled submit-to-completion per dispatch\n";
  if (faster || slower) std::cout<<"SPEEDUP: "<<median(ratio)<<"\n";
  std::cout<<"VERDICT: "<<(faster?"FASTER":slower?"SLOWER":"INDISTINGUISHABLE")<<"\nDONE\n";
  return {};
}

[[nodiscard]] Status append(const std::shared_ptr<ZeContext>& ctx,const Nvfp4Attention& previous,const Nvfp4Attention& candidate,
              std::string_view mode,uint32_t boundary,uint32_t tokens,std::ofstream& raw) {
  auto group=std::make_shared<int>();
  const auto branch=[&]() -> Result<SplitKv> {
    ZERO_ASSIGN(prefix,Nvfp4Rows::create(ctx,group,kv,boundary));
    ZERO_ASSIGN(tail,Nvfp4Rows::create(ctx,group,kv,tokens));
    return SplitKv::attach(std::move(prefix),boundary,std::move(tail));
  };
  ZERO_ASSIGN(left,branch());
  ZERO_ASSIGN(right,branch());
  const auto input=[&](size_t n,uint32_t seed)->Result<ZeBuffer> {
    ZERO_ASSIGN(buffer,ZeBuffer::create(*ctx,n*4,ZeMemory::device_unfilled));
    std::vector<float> data(n);
    for (size_t i=0;i<n;++i) data[i]=float(int((i*37+seed)%251)-125)/97.f;
    ZERO_CHECK(ctx->copy(buffer.mapped(),data.data(),n*4));
    return buffer;
  };
  ZERO_ASSIGN(qg,input(tokens*heads*512,1));
  ZERO_ASSIGN(qw,input(256,2));
  ZERO_ASSIGN(kw,input(256,3));
  ZERO_ASSIGN(k,input(tokens*kv*256,4));
  ZERO_ASSIGN(v,input(tokens*kv*256,5));
  ZERO_ASSIGN(x,input(tokens*heads*256,6));
  ZERO_ASSIGN(y,input(tokens*heads*256,7));
  ZERO_ASSIGN(step,ZeBuffer::create(*ctx,16));
  const uint32_t params[]={boundary,tokens,std::bit_cast<uint32_t>(1e-6f),std::bit_cast<uint32_t>(1e7f)};
  std::ranges::copy(params,step.data<uint32_t>());
  const uint32_t repeats=tokens==1?128:32;
  ZERO_ASSIGN(a,ZeBatch::create(*ctx,repeats));
  ZERO_ASSIGN(b,ZeBatch::create(*ctx,repeats));
  for (uint32_t i=0;i<repeats;++i) {
    ZERO_CHECK(previous.prepare(a,left,qg,qw,kw,x,k,v,step,tokens,64));
    ZERO_CHECK(candidate.prepare(b,right,qg,qw,kw,y,k,v,step,tokens,64));
  }
  const auto check=[&]() -> Status {
    const auto same=[&](const ZeBuffer& first,const ZeBuffer& second)->Status {
      std::vector<uint8_t> l(first.size()),r(second.size());
      ZERO_CHECK(ctx->copy(l.data(),first.mapped(),l.size()));
      ZERO_CHECK(ctx->copy(r.data(),second.mapped(),r.size()));
      if (l!=r) return failure("split append output differs");
      return {};
    };
    ZERO_CHECK(same(x,y));
    ZERO_CHECK(same(left.tail().keys(),right.tail().keys()));
    return same(left.tail().values(),right.tail().values());
  };
  return measure(a,b,check,mode,repeats,raw);
}

[[nodiscard]] Status compare(const char* directory,std::string_view mode,const char* path,const char* baseline,
                             uint32_t expected_grfs,bool grouped_control) {
  const bool prep=mode.starts_with("prep-");
  const bool sparse=mode.starts_with("qsa-");
  if (!prep && !sparse && !mode.starts_with("dense-")) return failure("expected dense, qsa or prep");
  auto shape=mode.substr(mode.find('-')+1);
  auto dash=shape.find('-');
  if (dash==shape.npos) return failure("expected PREFIX-QUERIES");
  ZERO_ASSIGN(boundary,parse_number<uint32_t>(shape.substr(0,dash),"prefix"));
  shape.remove_prefix(dash+1);
  const auto separator=shape.find('-');
  ZERO_ASSIGN(tokens,parse_number<uint32_t>(shape.substr(0,separator),"queries"));
  ZERO_ASSIGN(history,parse_number<uint32_t>(separator==shape.npos?"0":shape.substr(separator+1),"private history"));
  if (!tokens || tokens>qwen4_attn_slice || !boundary || boundary>131072 || history>131072-boundary ||
      (sparse && boundary+history<blocks*4)) return failure("invalid benchmark shape");
  std::ofstream raw(path);
  if (!raw) return failure("cannot write paired sample file");
  ZERO_ASSIGN(owner,ZeContext::create());
  std::shared_ptr<ZeContext> ctx=std::move(owner);
  ZERO_ASSIGN(kernels,Nvfp4Attention::create(*ctx,directory,expected_grfs));
  std::optional<Nvfp4Attention> prior;
  if (baseline) {
    ZERO_ASSIGN(old,Nvfp4Attention::create(*ctx,baseline,128,grouped_control));
    prior.emplace(std::move(old));
  }
  if (prep) {
    if (!prior || history) return failure("append benchmark requires a baseline kernel directory and no history");
    return append(ctx,*prior,kernels,mode,boundary,tokens,raw);
  }
  const uint32_t length=boundary+history+tokens, width=sparse?qwen4_qsa_row(blocks):0;
  auto group=std::make_shared<int>();
  auto allocate=[&](uint32_t n) {return Nvfp4Rows::create(ctx,group,kv,n);};
  ZERO_ASSIGN(full,allocate(length));
  ZERO_ASSIGN(prefix,allocate(boundary));
  ZERO_ASSIGN(tail,allocate(history+tokens));
  std::vector<uint8_t> data(size_t(length)*stride);
  for (uint32_t v=0;v<2;++v) {
    for (size_t i=0;i<data.size();++i)
      data[i]=i%144<128?uint8_t(i*37+i/stride*13+v*11):uint8_t(36+(i+i/stride+v)%20);
    const auto copy=[&](const Nvfp4Rows& rows,size_t offset) {
      auto& dest=v?rows.values():rows.keys();
      return ctx->copy(dest.mapped(),data.data()+offset,dest.size());
    };
    ZERO_CHECK(copy(*full,0));
    ZERO_CHECK(copy(*prefix,0));
    ZERO_CHECK(copy(*tail,size_t(boundary)*stride));
  }
  ZERO_ASSIGN(fork,SplitKv::attach(std::move(prefix),boundary,std::move(tail)));
  const std::shared_ptr<const Nvfp4Rows> whole=std::move(full);
  std::vector<float> query(size_t(tokens)*heads*256);
  for (size_t i=0;i<query.size();++i) query[i]=float(int(i%113)-56)/127.f;
  ZERO_ASSIGN(q,ZeBuffer::create(*ctx,query.size()*4,ZeMemory::device_unfilled));
  ZERO_CHECK(ctx->copy(q.mapped(),query.data(),q.size()));
  ZERO_ASSIGN(index,ZeBuffer::create(*ctx,size_t(tokens)*(sparse?width:4)*4));
  for (uint32_t t=0;t<tokens;++t) {
    const uint32_t n=boundary+history+t+1;
    auto* row=index.data<uint32_t>()+t*(sparse?width:4);
    if (!sparse) { row[0]=n-1; continue; }
    // Sample complete four-token blocks including both ends, then the unfinished tail.
    for (uint32_t b=0;b<blocks;++b) {
      const auto base=b*(n/4-1)/(blocks-1)*4;
      for (uint32_t j=0;j<4;++j) row[++row[0]]=base+j;
    }
    for (uint32_t j=n/4*4;j<n;++j) row[++row[0]]=j;
  }
  const size_t bytes=size_t(tokens)*heads*runs*258*4;
  ZERO_ASSIGN(before,ZeBuffer::create(*ctx,bytes,ZeMemory::device));
  ZERO_ASSIGN(after,ZeBuffer::create(*ctx,bytes,ZeMemory::device));
  const uint32_t repeats=tokens==1?16:2;
  ZERO_ASSIGN(a,ZeBatch::create(*ctx,repeats));
  ZERO_ASSIGN(b,ZeBatch::create(*ctx,repeats));
  for (uint32_t i=0;i<repeats;++i) {
    if (prior) ZERO_CHECK(prior->record(a,fork,q,before,index,width,tokens,runs,length));
    else ZERO_CHECK(kernels.record(a,whole,q,before,index,width,tokens,runs));
    ZERO_CHECK(kernels.record(b,fork,q,after,index,width,tokens,runs,length));
  }
  const auto check=[&]() -> Status {
    std::vector<uint8_t> left(bytes),right(bytes);
    ZERO_CHECK(ctx->copy(left.data(),before.mapped(),bytes));
    ZERO_CHECK(ctx->copy(right.data(),after.mapped(),bytes));
    if (left!=right) return failure("attention partials differ");
    return {};
  };
  return measure(a,b,check,mode,repeats,raw);
}
}
}

int main(int argc,char** argv) {
  const bool wide=argc>=6 && std::string_view(argv[5])=="--grf256";
  const bool single=argc>=6 && std::string_view(argv[argc-1])=="--one-head";
  if (argc!=4 && argc!=5+int(wide)+int(single)) {
    std::cerr<<"usage: qwen4_split_kv_bench KERNEL_DIR MODE-PREFIX-QUERIES[-HISTORY] SAMPLES.csv "
                "[BASELINE_KERNEL_DIR [--grf256] [--one-head]]\n";
    return 1;
  }
  if (auto result=zero::compare(argv[1],argv[2],argv[3],argc>=5?argv[4]:nullptr,wide?256:128,!single); !result) {
    std::cerr<<result.error().message<<'\n';
    std::cout<<"CORRECTNESS: fail\nVERDICT: ERROR\nDONE\n";
    return 1;
  }
}

// Before tokens select: today's dense path (attn_full_prefill_nvfp4 from 32 tokens on, else attn_g8_nvfp4 with its merge) against
// qsa_select with attn_qsa_prefill_nvfp4. GPU ms, median of alternating rounds, and whether the bits agree. Usage: early KERNEL_DIR ROUNDS
#include "layers/attn.hpp"
#include "runner/kernel.hpp"
#include "runner/test_support.hpp"
#include "ze/batch.hpp"
#include <algorithm>
#include <cstdio>
using namespace zero;
int main(int argc,char** argv) {
  test_require(argc==3,"usage: early KERNEL_DIR ROUNDS");
  auto context=test_value(ZeContext::create());
  auto& c=*context;
  const auto load=[&](const char* name) { return test_value(Qwen4ZeKernel::load(c,argv[1],name)); };
  const auto g8=load("attn_g8_nvfp4"), merge=load("attn_merge_q16_compact"), full=load("attn_full_prefill_nvfp4"),
      select=load("qsa_select"), sparse=load("attn_qsa_prefill_nvfp4");
  const int rounds=std::atoi(argv[2]);
  std::mt19937 rng(7);
  const auto device=[&](const auto& data) {
    auto b=test_value(ZeBuffer::create(c,data.size()*4,ZeMemory::device));
    test_ok(c.copy(b.mapped(),data.data(),data.size()*4));
    return b;
  };
  const auto u=[](uint32_t v) { return ZeArg::u32(v); };
  constexpr uint32_t kv=2, heads=16, blocks=128, kept=qwen4_attn_qsa_blocks, width=qwen4_qsa_row(kept);
  const auto cache=[&] {
    std::vector<uint32_t> words(size_t(2048)*kv*36);
    auto* p=reinterpret_cast<uint8_t*>(words.data());
    for (size_t i=0;i<words.size()*4;++i) p[i]=uint8_t(i%144<128?rng():24+rng()%24);
    return device(words);
  };
  const auto keys=cache(), values=cache();
  for (const uint32_t t:{8u,16u,24u,32u,40u,48u,56u,64u,72u,80u}) {
    const auto q=device(qwen4_test_noise(rng,size_t(t)*heads*256,1.f)), qg=device(qwen4_test_noise(rng,size_t(t)*heads*512,2.f));
    const auto scores=device(std::vector<uint32_t>(size_t(t)*kept)), cells=device(std::vector<uint32_t>(size_t(t)*width));
    const auto partials=device(std::vector<uint32_t>(size_t(t)*heads*qwen4_attn_segments*258));
    const std::vector<uint32_t> fill(size_t(t)*blocks*17);
    const auto want=device(fill), got=device(fill);
    for (const uint32_t position:{0u,16u,64u,144u,256u,400u,576u,784u,1024u,1296u,1600u,1968u}) {
      std::vector<uint32_t> entries(size_t(t)*4);
      for (uint32_t i=0;i<t;++i) entries[i*4]=position+i;
      const auto steps=device(entries);
      const uint32_t runs=std::min(qwen4_attn_segments,(position+t-1)/64+1);
      const auto open=device(std::vector<uint32_t>{kv,t,runs});
      auto a=test_value(ZeBatch::create(c,2)), b=test_value(ZeBatch::create(c,2));
      if (qwen4_attn_full_width(t))
        test_ok(a.add("full",full.kernel,{kv,t/8,1},{128,1,1},{q,qg,keys,values,steps,partials,want,u(kv),u(t),u(0)}));
      else {
        test_ok(a.add("g8",g8.kernel,{kv,t,runs},{128,1,1},{q,partials,keys,values,steps,u(kv)}));
        test_ok(a.add("merge",merge.kernel,{heads,t,1},{64,1,1},{partials,qg,want,u(t),u(heads),u(0),open}));
      }
      test_ok(b.add("select",select.kernel,{t,1,1},{128,1,1},{scores,cells,steps,u(kept),u(kept),u(width)}));
      test_ok(b.add("sparse",sparse.kernel,{kv,t,1},{128,1,1},{q,qg,keys,values,cells,partials,got,u(width),u(kv),u(t),u(0)}));
      test_ok(a.prepare());
      test_ok(b.prepare());
      std::vector<double> ms[3];
      for (int r=0;r<rounds+3;++r) for (int k=0;k<2;++k) {
        const bool first=(r+k)%2;
        auto& batch=first?a:b;
        test_ok(batch.run(true));
        const auto times=test_value(batch.timings());
        if (r<3) continue;
        ms[first?0:1].push_back(times.total_ms);
        if (!first) ms[2].push_back(times.dispatch_ms[0]);
      }
      std::vector<uint32_t> x(fill.size()), y(fill.size());
      test_ok(c.copy(x.data(),want.mapped(),x.size()*4));
      test_ok(c.copy(y.data(),got.mapped(),y.size()*4));
      for (auto& v:ms) std::ranges::nth_element(v,v.begin()+rounds/2);
      const double now=ms[0][rounds/2], list=ms[1][rounds/2];
      const bool rule=qwen4_attn_qsa_early(t,position+t-1);
      std::printf("%3u at %4u  now %.3f  list %.3f (select %.3f)  %.2fx  rule %-4s %s%s\n",t,position,now,list,ms[2][rounds/2],now/list,
                  rule?"list":"now",x==y?"same":"DIFFERENT",(rule?list:now)>1.03*std::min(now,list)?"  <- slower choice":"");
    }
  }
}

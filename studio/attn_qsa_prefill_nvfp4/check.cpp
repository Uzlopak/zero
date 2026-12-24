// Bits and GPU time of a prompt slice's sparse attention: attn_qsa_nvfp4 then attn_merge_q16_compact, against attn_qsa_prefill_nvfp4,
// which does both. Not part of the build. Usage: check SHIPPED_DIR NEW_DIR|- FIRST TOKENS [ROUNDS] [CHURN]
//   FIRST: position of the slice's first token. CHURN: percent of its 512 blocks a token picks at random, the others being the
//   same for all tokens of the slice (real selections were not sampled). NEW_DIR "-" times the old pair alone.
#include "layers/attn.hpp"
#include "runner/kernel.hpp"
#include "runner/test_support.hpp"
#include "ze/batch.hpp"

#include <algorithm>
#include <cstdio>
#include <cstdlib>
#include <numeric>
#include <string>
using namespace zero;
int main(int argc,char** argv) {
  test_require(argc>=5,"usage: check SHIPPED_DIR NEW_DIR|- FIRST TOKENS [ROUNDS] [CHURN]");
  auto context=test_value(ZeContext::create());
  auto& c=*context;
  const bool only=std::string(argv[2])=="-";
  const auto qsa=test_value(Qwen4ZeKernel::load(c,argv[1],"attn_qsa_nvfp4")), merge=test_value(Qwen4ZeKernel::load(c,argv[1],"attn_merge_q16_compact"));
  const uint32_t position=std::atoi(argv[3]), T=std::atoi(argv[4]), rounds=argc>5?std::atoi(argv[5]):1, churn=argc>6?std::atoi(argv[6]):20;
  constexpr uint32_t kv=2, heads=16, m=1024, first=256, blocks=heads*8, kept=512, width=qwen4_qsa_row(kept), runs=qwen4_attn_segments;
  const uint32_t rows=position+T;
  std::mt19937 rng(5);
  const auto device=[&](const auto& data) {
    auto b=test_value(ZeBuffer::create(c,data.size()*4,ZeMemory::device));
    test_ok(c.copy(b.template data<char>(),data.data(),data.size()*4));
    return b;
  };
  const auto cache=[&] {
    std::vector<uint32_t> words(size_t(rows)*kv*36);
    auto* p=reinterpret_cast<uint8_t*>(words.data());
    for (size_t r=0;r<size_t(rows)*kv;++r)
      for (size_t i=0;i<144;++i) p[r*144+i]=uint8_t(i<128?rng():r%9?24+rng()%24:rng()%127);
    return device(words);
  };
  const auto q=device(qwen4_test_noise(rng,size_t(T)*heads*256,1.f)), qg=device(qwen4_test_noise(rng,size_t(T)*heads*512,2.f));
  const auto keys=cache(), values=cache();
  std::vector<uint32_t> cells(size_t(T)*width), order(position/4);
  std::iota(order.begin(),order.end(),0u);
  std::ranges::shuffle(order,rng);
  for (uint32_t t=0;t<T;++t) {
    uint32_t* row=&cells[size_t(t)*width], at=position+t, whole=(at+1)/4;
    if (whole<=kept) {
      row[0]=at+1;
      for (uint32_t i=0;i<=at;++i) row[1+i]=i;
      continue;
    }
    std::vector<uint8_t> take(whole);
    const uint32_t shared=kept-kept*churn/100;
    uint32_t n=0;
    for (;n<shared;++n) take[order[n]]=1;
    while (n<kept) { auto& b=take[rng()%whole]; if (!b) { b=1; ++n; } }
    n=0;
    for (uint32_t b=0;b<whole;++b) if (take[b]) for (uint32_t i=0;i<4;++i) row[1+n++]=b*4+i;
    for (uint32_t i=whole*4;i<=at;++i) row[1+n++]=i;
    row[0]=n;
  }
  const auto selected=device(cells);
  const auto closed=qwen4_test_upload(c,std::vector<uint32_t>{0,0,0});  // a closed dense gate: 32 runs
  const std::vector<uint32_t> fill(size_t(m)*blocks+size_t(m)/8*blocks*128,0xA5A5A5A5u);
  const auto partials=device(std::vector<uint32_t>(size_t(T)*heads*32*258)), weights=device(std::vector<uint32_t>(size_t(T)*kv*33*512));
  const auto a=device(fill), b=device(fill);
  const auto u=[](uint32_t v) { return ZeArg::u32(v); };
  auto pair=test_value(ZeBatch::create(c,2)), one=test_value(ZeBatch::create(c,1));
  test_ok(pair.add("attn_qsa",qsa.kernel,{kv,T,runs},{128,1,1},{q,partials,keys,values,selected,u(width),u(kv)}));
  test_ok(pair.add("merge",merge.kernel,{heads,T,1},{64,1,1},{partials,qg,a,u(m),u(heads),u(first),closed}));
  test_ok(pair.prepare());
  std::optional<Qwen4ZeKernel> fused;
  if (!only) {
    fused.emplace(test_value(Qwen4ZeKernel::load(c,argv[2],"attn_qsa_prefill_nvfp4")));
    test_ok(one.add("fused",fused->kernel,{kv,T,1},{128,1,1},{q,qg,keys,values,selected,weights,b,u(width),u(kv),u(m),u(first)}));
    test_ok(one.prepare());
  }
  std::vector<double> ms[3];
  for (uint32_t r=0;r<rounds;++r) {
    test_ok(pair.run(true));
    const auto times=test_value(pair.timings());
    ms[0].push_back(times.total_ms);
    ms[2].push_back(times.dispatch_ms[0]);
    if (only) continue;
    test_ok(one.run(true));
    ms[1].push_back(test_value(one.timings()).total_ms);
  }
  for (auto& v:ms) std::ranges::sort(v);
  const double old=ms[0][rounds/2];
  std::printf("positions %u-%u, churn %u%%: old %.2f ms (attention %.2f)",position,rows-1,churn,old,ms[2][rounds/2]);
  if (only) { std::printf("\n"); return 0; }
  std::vector<uint32_t> x(fill.size()), y(fill.size());
  test_ok(c.copy(x.data(),a.data<char>(),x.size()*4));
  test_ok(c.copy(y.data(),b.data<char>(),y.size()*4));
  size_t scales=0, tiles=0;
  for (size_t i=0;i<x.size();++i) if (x[i]!=y[i]) ++(i<size_t(m)*blocks?scales:tiles);
  const double now=ms[1][rounds/2];
  std::printf(", new %.2f ms (%.2f-%.2f), %.2fx; differ: %zu scales, %zu tile words\n",now,ms[1][rounds/10],ms[1][rounds-1-rounds/10],old/now,scales,tiles);
  return scales+tiles?1:0;
}

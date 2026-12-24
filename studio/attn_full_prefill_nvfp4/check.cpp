// Bits and GPU time of a prompt slice's full attention: attn_g8_nvfp4 then attn_merge_q16_compact, against attn_full_prefill_nvfp4,
// which does both. Not part of the build. Usage: check SHIPPED_DIR NEW_DIR FIRST TOKENS [ROUNDS] [STEP] [GROUP]
//   FIRST: position of the slice's first token; STEP: distance between its tokens (uneven key counts).
#include "runner/kernel.hpp"
#include "runner/test_support.hpp"
#include "ze/batch.hpp"

#include <algorithm>
#include <cstdio>
#include <cstdlib>
using namespace zero;
int main(int argc,char** argv) {
  test_require(argc>=5,"usage: check SHIPPED_DIR NEW_DIR FIRST TOKENS [ROUNDS] [STEP] [GROUP]");
  auto context=test_value(ZeContext::create());
  auto& c=*context;
  const auto g8=test_value(Qwen4ZeKernel::load(c,argv[1],"attn_g8_nvfp4")), merge=test_value(Qwen4ZeKernel::load(c,argv[1],"attn_merge_q16_compact"));
  const auto full=test_value(Qwen4ZeKernel::load(c,argv[2],"attn_full_prefill_nvfp4"));
  const uint32_t position=std::atoi(argv[3]), T=std::atoi(argv[4]), rounds=argc>5?std::atoi(argv[5]):1, stride=argc>6?std::atoi(argv[6]):1, group=argc>7?std::atoi(argv[7]):8;
  constexpr uint32_t kv=2, heads=16, m=1024, first=256, blocks=heads*8;
  const uint32_t rows=position+(T-1)*stride+1, runs=(rows+63)/64;
  test_require(rows<=2048 && T%8==0,"at most 2,048 keys and a multiple of eight tokens");
  std::mt19937 rng(5);
  const auto device=[&](const auto& data) {
    auto b=test_value(ZeBuffer::create(c,data.size()*4,ZeMemory::device));
    test_ok(c.copy(b.template data<char>(),data.data(),data.size()*4));
    return b;
  };
  // Rows as the encoder writes them: codes, then scales from 2^-4 to 2^-1, one row in nine with scales from the whole range.
  const auto cache=[&] {
    std::vector<uint32_t> words(size_t(rows)*kv*36);
    auto* p=reinterpret_cast<uint8_t*>(words.data());
    for (size_t r=0;r<size_t(rows)*kv;++r)
      for (int i=0;i<144;++i) p[r*144+i]=uint8_t(i<128?rng():r%9?24+rng()%24:rng()%127);
    return device(words);
  };
  const auto q=device(qwen4_test_noise(rng,size_t(T)*heads*256,1.f)), qg=device(qwen4_test_noise(rng,size_t(T)*heads*512,2.f));
  const auto keys=cache(), values=cache();
  std::vector<uint32_t> steps(T*4);
  for (uint32_t t=0;t<T;++t) steps[t*4]=position+t*stride;
  const auto step=device(steps);
  const auto dense=qwen4_test_upload(c,std::vector<uint32_t>{kv,T,runs});
  const std::vector<uint32_t> fill(size_t(m)*blocks+size_t(m)/8*blocks*128,0xA5A5A5A5u);
  const auto partials=device(std::vector<uint32_t>(size_t(T)*heads*32*258)), weights=device(std::vector<uint32_t>(size_t(T)*heads/4*8704));
  const auto a=device(fill), b=device(fill);
  const auto u=[](uint32_t v) { return ZeArg::u32(v); };
  auto pair=test_value(ZeBatch::create(c,2)), one=test_value(ZeBatch::create(c,1));
  test_ok(pair.add("attn_g8",g8.kernel,{kv,T,runs},{128,1,1},{q,partials,keys,values,step,u(kv)}));
  test_ok(pair.add("merge",merge.kernel,{heads,T,1},{64,1,1},{partials,qg,a,u(m),u(heads),u(first),dense}));
  test_ok(one.add("full",full.kernel,{kv,T/group,1},{128,1,1},{q,qg,keys,values,step,weights,b,u(kv),u(m),u(first)}));
  test_ok(pair.prepare());
  test_ok(one.prepare());
  std::vector<double> ms[2];
  for (uint32_t r=0;r<rounds;++r) {
    test_ok(pair.run(true));
    ms[0].push_back(test_value(pair.timings()).total_ms);
    test_ok(one.run(true));
    ms[1].push_back(test_value(one.timings()).total_ms);
  }
  std::vector<uint32_t> x(fill.size()), y(fill.size());
  test_ok(c.copy(x.data(),a.data<char>(),x.size()*4));
  test_ok(c.copy(y.data(),b.data<char>(),y.size()*4));
  size_t scales=0, tiles=0, written=0;
  for (size_t i=0;i<x.size();++i) {
    written+=x[i]!=fill[0];
    if (x[i]==y[i]) continue;
    if (scales+tiles<6) std::printf("  word %zu (%s): %08x / %08x\n",i,i<size_t(m)*blocks?"scale":"tile",x[i],y[i]);
    ++(i<size_t(m)*blocks?scales:tiles);
  }
  for (auto& v:ms) std::ranges::sort(v);
  const double old=ms[0][rounds/2], now=ms[1][rounds/2];
  std::printf("positions %u-%u, %u tokens: %zu words written, differ: %zu scales, %zu tile words; %.2f ms, new %.2f ms (%.2f-%.2f), %.2fx\n",
              position,rows-1,T,written,scales,tiles,old,now,ms[1][rounds/10],ms[1][rounds-1-rounds/10],old/now);
  return scales+tiles?1:0;
}

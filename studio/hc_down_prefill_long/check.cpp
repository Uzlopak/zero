// The pair with the packed copy (old: hc_pack's pack-always, hc_down_prefill_long's packed-input) against the pair without it
// (new): the shipped hc_pack and a hc_down_prefill_long that reads the residual and the norm weights.
// check bits [LONG.bin]           every token count, both combine and tiled settings, bits of residual, norms, low and tiles
// check time TOKENS ROUNDS old|new [LONG.bin]
// LONG.bin is the shipped kernel by default, or any variant that reads the residual (residual-input*, block-input*).
// Assemble first, from the repository root, into build/pack-chain/ (ocloc returns 0 on a rejected instruction):
//   hc_pack/variants/pack-always          -> build/pack-chain/pack-always.bin   (kernel hc_pack)
//   hc_down_prefill_long/variants/VARIANT -> build/pack-chain/VARIANT.bin       (kernel hc_down_prefill_long)
// each with `cp -R VARIANT/. DIR && ocloc asm -file KERNEL.bin -dump DIR -device arl-h`.
#include "runner/kernel.hpp"
#include "runner/test_support.hpp"
#include "ze/batch.hpp"
#include <algorithm>
#include <cstdio>
#include <cstring>
#include <map>
using namespace zero;

namespace {
constexpr size_t H=2048;
struct Run {
  std::vector<char> bits;
  std::vector<double> total,pack,down;
};
}

int main(int argc,char** argv) {
  auto ctx=test_value(ZeContext::create());
  auto& c=*ctx;
  const bool timing=argc>1 && std::string(argv[1])=="time";
  const std::string only=timing && argc>4?argv[4]:"";
  const int long_at=timing?5:2;
  const std::string long_new=argc>long_at?argv[long_at]:"build/ze/hc_down_prefill_long.bin";
  auto load=[&](const std::string& file,const char* kernel) {
    auto module=test_value(ZeModule::load(c,file));
    auto k=test_value(module.kernel(kernel));
    return std::pair(std::move(module),std::move(k));
  };
  const auto pack_old=load("build/pack-chain/pack-always.bin","hc_pack"),pack_new=load("build/ze/hc_pack.bin","hc_pack");
  const auto down_old=load("build/pack-chain/packed-input.bin","hc_down_prefill_long"),down_new=load(long_new,"hc_down_prefill_long");
  auto u=[](uint32_t v){return ZeArg::u32(v);};
  int failures=0;
  auto one=[&](uint32_t m,uint32_t combine,uint32_t tiled,uint32_t rounds) {
    std::mt19937 rng(3+m);
    auto raw=[&](size_t floats){return test_value(ZeBuffer::create(c,floats*4,ZeMemory::device));};
    auto put=[&](const ZeBuffer& b,const std::vector<float>& v){test_ok(c.copy(b.data<char>(),v.data(),v.size()*4));};
    auto up=[&](size_t n,float s=1.f){auto v=qwen4_test_noise(rng,n,s);auto b=raw(n);put(b,v);return b;};
    const size_t tiles_floats=((m+7)/8)*2048;
    const auto vx=qwen4_test_noise(rng,size_t(m)*4*H,1.f),vl=qwen4_test_noise(rng,size_t(m)*260,1.f),vt=qwen4_test_noise(rng,tiles_floats,1.f);
    const auto x=raw(vx.size()),low=raw(vl.size()),tiles=raw(tiles_floats);
    const auto w=up(4*H),packed=raw(size_t(m)*4*H),norms=raw(size_t(m)*4),block=up(size_t(m)*H,1e-3f),words=up(264*2*H);
    std::vector<uint16_t> hv(264*512);
    for(auto& h:hv) h=uint16_t(0x1000+rng()%0x1800);
    const auto scales=raw(264*256);
    test_ok(c.copy(scales.data<char>(),hv.data(),hv.size()*2));
    std::array<ZeBatch,2> b{test_value(ZeBatch::create(c,2)),test_value(ZeBatch::create(c,2))};
    for(int i=0;i<2;++i) test_ok(b[i].add("pack",(i?pack_new:pack_old).second,{m*4,1,1},{128,1,1},
        {x,w,packed,norms,block,low,ZeArg::f32(1e-6f),u(combine)}));
    const ZeBuffer& out=tiled?tiles:low;
    test_ok(b[0].add("down",down_old.second,{1,(m+31)/32,1},{256,1,1},{packed,norms,words,scales,low,u(m),out,u(tiled)}));
    test_ok(b[1].add("down",down_new.second,{1,(m+31)/32,1},{256,1,1},{x,norms,words,scales,low,u(m),out,u(tiled),w}));
    for(auto& q:b) test_ok(q.prepare());
    auto reset=[&](){put(x,vx);put(low,vl);put(tiles,vt);};
    if(timing) {
      Run r;
      const int i=only=="new";
      for(uint32_t k=0;k<rounds;++k) {
        if(combine) put(x,vx);
        put(low,vl);
        test_ok(b[i].run(true));
        const auto q=test_value(b[i].timings());
        r.total.push_back(q.total_ms*1e3);
        r.pack.push_back(q.dispatch_ms[0]*1e3);
        r.down.push_back(q.dispatch_ms[1]*1e3);
      }
      for(auto* v:{&r.total,&r.pack,&r.down}) std::ranges::sort(*v);
      const size_t p=rounds/2;
      printf("m=%-5u %s  pair %8.1f  pack %8.1f  down %8.1f us (median of %u)\n",m,only.c_str(),r.total[p],r.pack[p],r.down[p],rounds);
      return;
    }
    std::vector<char> first;
    int differ=0;
    for(uint32_t round=0;round<rounds;++round) for(int i=0;i<2;++i) {
      reset();
      test_ok(b[i].run());
      std::vector<char> o((vx.size()+vl.size()+size_t(m)*4+tiles_floats)*4);
      size_t at=0;
      auto get=[&](const ZeBuffer& from,size_t floats){test_ok(c.copy(o.data()+at,from.data<char>(),floats*4));at+=floats*4;};
      get(x,vx.size());get(low,vl.size());get(norms,size_t(m)*4);get(tiles,tiles_floats);
      if(first.empty()) first=o;
      else differ+=o!=first;
    }
    printf("m=%-5u combine=%u tiled=%u  %d of %u runs differ from the first old one\n",m,combine,tiled,differ,2*rounds-1);
    failures+=differ;
  };
  if(timing) {
    one(uint32_t(atoi(argv[2])),1,1,uint32_t(atoi(argv[3])));
    return 0;
  }
  for(uint32_t m:{1u,8u,31u,32u,33u,128u,129u,136u,200u,255u,256u,512u,1000u,1023u,1024u})
    for(uint32_t combine:{0u,1u}) for(uint32_t tiled:{0u,1u}) one(m,combine,tiled,5);
  printf("%s\n",failures?"FAILED":"all bits equal");
  return failures?1:0;
}

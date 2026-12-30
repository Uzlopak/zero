// check MERGED_DIR OLD_DIR ROUNDS: hc_up_mix_1 against the two kernels it replaces, hc_up_mix_row (packed = 0) and
// hc_up_mix_gdn_decode (packed = 1), 2048 channels and 260 low-rank values. Every byte of mixed, x16 and x16lo is
// compared, on ordinary, large, special and tiny residuals, then each pair is timed over 40 layers with their own
// weights (ROUNDS 0: bits only).
// Build from the root:
//   g++ -std=c++23 -O2 -fno-exceptions -Isrc studio/hc_up_mix_1/check.cpp -Wl,--start-group build/libqwen4_ze.a
//     build/libzero_ze.a build/libzero_core.a build/librapidyaml.a build/libsimdjson.a -Wl,--end-group -lze_loader -lpthread
//     -o build/unify/hc_up_mix_1_check
#include "runner/kernel.hpp"
#include "runner/test_support.hpp"
#include "ze/batch.hpp"
#include <algorithm>
#include <bit>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <random>
#include <vector>
using namespace zero;

namespace {
constexpr uint32_t kWidth=2048, kStreams=4, kLows=260, kRow=212, kLayers=40;
ZeBuffer device(ZeContext& c,size_t bytes) { return test_value(ZeBuffer::create(c,bytes,ZeMemory::device)); }
void upload(ZeContext& c,const ZeBuffer& b,const void* data,size_t bytes) { test_ok(c.copy(b.data<char>(),data,bytes)); }
std::vector<uint8_t> read(ZeContext& c,const ZeBuffer& b) {
  std::vector<uint8_t> v(b.size());
  test_ok(c.copy(v.data(),b.data<char>(),v.size()));
  return v;
}
}

int main(int argc,char** argv) {
  test_require(argc==4,"check MERGED_DIR OLD_DIR ROUNDS");
  auto context=test_value(ZeContext::create());
  auto& c=*context;
  const int rounds=std::atoi(argv[3]);
  const auto merged=test_value(Qwen4ZeKernel::load(c,argv[1],"hc_up_mix_1"));
  const auto row=test_value(Qwen4ZeKernel::load(c,argv[2],"hc_up_mix_row"));
  const auto pack=test_value(Qwen4ZeKernel::load(c,argv[2],"hc_up_mix_gdn_decode"));
  std::mt19937 rng(11);
  const auto unit=[&]{ return float(int(rng()%2001)-1000)/1000.f; };
  const auto u=[](uint32_t v){ return ZeArg::u32(v); };
  const size_t up_bytes=size_t(kWidth)*kRow*kStreams, mixed_bytes=(kWidth+8)*4, plane_bytes=16384;
  const auto low=device(c,1088), up=device(c,kLayers*up_bytes), residual=device(c,32768), norm=device(c,kLayers*32768),
      norms=device(c,64), mixed=device(c,kLayers*mixed_bytes), x16=device(c,plane_bytes), x16lo=device(c,plane_bytes);
  { std::vector<uint32_t> v(up.size()/4);
    for (auto& x:v) x=uint32_t(rng());
    upload(c,up,v.data(),up.size()); }
  const auto add=[&](ZeBatch& b,bool is_new,bool packed,uint32_t l) {
    const ZeArg weight(up,l*up_bytes), w(norm,size_t(l)*32768), out(mixed,l*mixed_bytes);
    if (is_new)
      return b.add("merged",merged.kernel,{1,kWidth/16,1},{64,1,1},
          {low,weight,residual,w,norms,out,u(1),u(kWidth),u(kLows),x16,x16lo,u(packed?1:0)});
    if (packed)
      return b.add("gdn_decode",pack.kernel,{1,kWidth/16,1},{64,1,1},
          {low,weight,residual,w,norms,out,u(1),u(kWidth),u(kLows),x16,x16lo});
    return b.add("row",row.kernel,{1,kWidth/16,1},{64,1,1},{low,weight,residual,w,norms,out,u(1),u(kWidth),u(kLows)});
  };

  const float special[]={0.0f,-0.0f,1e-40f,-1e-40f,6.1e-5f,-6.0e-5f,65504.0f,65520.0f,-70000.0f,3e38f,
                         std::bit_cast<float>(0x7f800000u),std::bit_cast<float>(0x7fc00000u),1.0009766f,-2.0000002f};
  const char* kinds[]={"ordinary","large","specials","tiny"};
  size_t failures=0, cases=0;
  for (const bool packed:{false,true}) {
    auto a=test_value(ZeBatch::create(c,kLayers)), b=test_value(ZeBatch::create(c,kLayers));
    for (uint32_t l=0;l<kLayers;++l) { test_ok(add(a,false,packed,l)); test_ok(add(b,true,packed,l)); }
    test_ok(a.prepare()); test_ok(b.prepare());
    for (int kind=0;kind<4;++kind)
      for (int seed=0;seed<8;++seed) {
        const float scale=kind==1?3000.f:kind==3?1e-5f:1.f;
        std::vector<float> lv(low.size()/4), r(residual.size()/4), w(norm.size()/4), n(norms.size()/4);
        for (auto& v:lv) v=unit()/65.f;
        for (auto& v:w) v=unit();
        for (auto& v:n) v=unit();
        for (auto& v:r) v=kind==2 && rng()%5==0 ? special[rng()%std::size(special)] : unit()*scale;
        upload(c,low,lv.data(),low.size()); upload(c,residual,r.data(),residual.size());
        upload(c,norm,w.data(),norm.size()); upload(c,norms,n.data(),norms.size());
        const auto run=[&](ZeBatch& batch) {
          const std::vector<uint8_t> guard(mixed.size(),0xcd), planes(plane_bytes,0xcd);
          upload(c,mixed,guard.data(),mixed.size());
          upload(c,x16,planes.data(),plane_bytes); upload(c,x16lo,planes.data(),plane_bytes);
          test_ok(batch.run());
          auto bytes=read(c,mixed);
          for (const ZeBuffer* plane:{&x16,&x16lo}) {
            const auto more=read(c,*plane);
            bytes.insert(bytes.end(),more.begin(),more.end());
          }
          return bytes;
        };
        const auto want=run(a), got=run(b);
        size_t wrong=0, written=0;
        for (size_t i=0;i<want.size();++i) { wrong+=got[i]!=want[i]; written+=want[i]!=0xcd; }
        ++cases;
        if (wrong || !written) {
          ++failures;
          std::printf("packed %d %s seed %d WRONG (%zu bytes differ, %zu written)\n",packed,kinds[kind],seed,wrong,written);
        }
      }
  }
  std::printf("%zu cases x %u layers, %zu failed\n",cases,kLayers,failures);
  std::fflush(stdout);
  if (failures || !rounds) return failures!=0;

  for (const bool packed:{false,true}) {
    auto a=test_value(ZeBatch::create(c,kLayers)), b=test_value(ZeBatch::create(c,kLayers));
    for (uint32_t l=0;l<kLayers;++l) { test_ok(add(a,false,packed,l)); test_ok(add(b,true,packed,l)); }
    test_ok(a.prepare()); test_ok(b.prepare());
    std::vector<double> x,y;
    for (int r=0;r<rounds+3;++r)
      for (int q=0;q<2;++q) {
        const int j=(q+r)&1;
        ZeBatch& batch=j?b:a;
        test_ok(batch.run(true));
        const auto t=test_value(batch.timings());
        if (r>=3) (j?y:x).push_back(t.total_ms*1000/kLayers);
      }
    std::ranges::sort(x); std::ranges::sort(y);
    std::printf("%-10s us a layer: old %6.2f, merged %6.2f, speed %.3f\n",packed?"gdn_decode":"row",x[x.size()/2],
                y[y.size()/2],x[x.size()/2]/y[y.size()/2]);
  }
  return 0;
}

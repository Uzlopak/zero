// check OLD NEW ROUNDS: hc_up_mix_batch16 of a build/ze folder (32 tokens x 64 channels a group) against the build of
// its .cl (16 tokens x 32 channels a group, 128 work-items) on short prompt pieces, 2048 channels and 256 rank rows.
// Bit for bit over the live tokens of `mixed`, then both timed over 40 layers that each have their own weights.
#include "runner/kernel.hpp"
#include "runner/test_support.hpp"
#include "ze/batch.hpp"
#include <algorithm>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <random>
#include <string>
using namespace zero;
namespace {
constexpr uint32_t kWidth=2048, kRank=256, kStreams=4, kRow=212, L=40, kMost=128;
ZeBuffer device(ZeContext& c,size_t bytes) { return test_value(ZeBuffer::create(c,bytes,ZeMemory::device)); }
void upload(ZeContext& c,ZeBuffer& b,const void* data,size_t bytes) { test_ok(c.copy(b.data<char>(),data,bytes)); }
std::vector<uint8_t> read(ZeContext& c,ZeBuffer& b) {
  auto stage=test_value(ZeBuffer::create(c,b.size())); test_ok(c.copy(stage.mapped(),b.data<char>(),b.size()));
  std::vector<uint8_t> v(b.size()); std::memcpy(v.data(),stage.data<char>(),v.size()); return v;
}
}
int main(int argc,char** argv) {
  test_require(argc==4,"check OLD NEW ROUNDS");
  auto context=test_value(ZeContext::create()); auto& c=*context;
  const int rounds=atoi(argv[3]);
  auto old_kernel=test_value(Qwen4ZeKernel::load(c,argv[1],"hc_up_mix_batch16"));
  auto new_kernel=test_value(Qwen4ZeKernel::load(c,argv[2],"hc_up_mix_batch16"));
  std::mt19937 rng(5);
  const auto unit=[&]{ return float(int(rng()%2001)-1000)/1000.f; };
  const auto u=[](uint32_t v){ return ZeArg::u32(v); };
  const size_t weight_bytes=size_t(kStreams)*kWidth*kRow, norm_bytes=size_t(kStreams)*kWidth*4,
               mixed_bytes=size_t(kMost)*kWidth*4;
  auto x=device(c,size_t(kMost)*kRank*4+1024), weights=device(c,L*weight_bytes),
       residual=device(c,size_t(kMost)*kStreams*kWidth*4), w=device(c,L*norm_bytes), norms=device(c,size_t(kMost)*16),
       mixed=device(c,L*mixed_bytes);
  { std::vector<uint16_t> v(weights.size()/2); for (auto& h:v) h=uint16_t(0x2000+rng()%0x1800); upload(c,weights,v.data(),weights.size()); }
  const auto floats=[&](ZeBuffer& b,float scale) {
    std::vector<float> v(b.size()/4); for (auto& f:v) f=unit()*scale; upload(c,b,v.data(),b.size());
  };
  floats(x,.05f); floats(residual,1.f); floats(w,1.f); floats(norms,1.f);
  for (const uint32_t m:{16u,24u,32u,40u,48u,56u,64u,128u}) {
    auto a_batch=test_value(ZeBatch::create(c,L)), b_batch=test_value(ZeBatch::create(c,L));
    const auto add=[&](ZeBatch& b,const Qwen4ZeKernel& k,uint32_t tokens,uint32_t channels,uint32_t group,uint32_t l) {
      test_ok(b.add("up",k.kernel,{(m+tokens-1)/tokens,kWidth/channels,1},{group,1,1},
          {x,ZeArg(weights,l*weight_bytes),residual,ZeArg(w,l*norm_bytes),norms,ZeArg(mixed,l*mixed_bytes),
           u(m),u(kWidth),u(kRank)}));
    };
    for (uint32_t l=0;l<L;++l) { add(a_batch,old_kernel,32,64,64,l); add(b_batch,new_kernel,16,32,128,l); }
    test_ok(a_batch.prepare()); test_ok(b_batch.prepare());
    const std::vector<uint8_t> clear(mixed.size(),0);
    upload(c,mixed,clear.data(),mixed.size()); test_ok(a_batch.run());
    const auto want=read(c,mixed);
    upload(c,mixed,clear.data(),mixed.size()); test_ok(b_batch.run());
    const auto got=read(c,mixed);
    size_t wrong=0,written=0;
    for (uint32_t l=0;l<L;++l) for (size_t i=l*mixed_bytes;i<l*mixed_bytes+size_t(m)*kWidth*4;++i) {
      wrong+=got[i]!=want[i]; written+=want[i]!=0;
    }
    if (wrong || !written) { std::printf("m %u WRONG (%zu bytes differ, %zu written)\n",m,wrong,written); return 1; }
    std::vector<double> a,b;
    for (int r=0;r<rounds+3;++r) for (int q=0;q<2;++q) {
      const int j=(q+r)&1; ZeBatch& batch=j?b_batch:a_batch;
      test_ok(batch.run(true));
      const auto t=test_value(batch.timings());
      if (r>=3) (j?b:a).push_back(t.total_ms*1000/L);
    }
    std::ranges::sort(a); std::ranges::sort(b);
    const size_t mid=a.size()/2, low=a.size()/10, high=a.size()*9/10;
    std::printf("m %u same bits; us a layer: asm %.2f (%.2f-%.2f), cl %.2f (%.2f-%.2f), speed %.3f\n",
                m,a[mid],a[low],a[high],b[mid],b[low],b[high],a[mid]/b[mid]);
  }
  return 0;
}

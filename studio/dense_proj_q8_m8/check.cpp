// check OLD NEW ROUNDS: dense_proj_q8_m8 of a build/ze folder against simd8-four-rows at the one shape that would use
// it, the shared expert's down projection when drafts are checked (512 channels, 2048 rows, 1 to 8 tokens). Bit for
// bit over y at every token count, then both timed over 40 layers that each have their own weights.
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
constexpr uint32_t K=512, N=2048, L=40, M=8;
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
  auto old_kernel=test_value(Qwen4ZeKernel::load(c,argv[1],"dense_proj_q8_m8"));
  auto new_kernel=test_value(Qwen4ZeKernel::load(c,argv[2],"dense_proj_q8_m8"));
  std::mt19937 rng(7);
  const auto unit=[&]{ return float(int(rng()%2001)-1000)/1000.f; };
  const auto u=[](uint32_t v){ return ZeArg::u32(v); };
  const size_t word_bytes=size_t(K)*N, scale_bytes=word_bytes/32*2, y_bytes=size_t(N)*M*4;
  auto x=device(c,size_t(M)*K*4), words=device(c,L*word_bytes), scales=device(c,L*scale_bytes), y=device(c,L*y_bytes);
  { std::vector<uint32_t> v(words.size()/4); for (auto& w:v) w=uint32_t(rng()); upload(c,words,v.data(),words.size()); }
  { std::vector<uint16_t> v(scales.size()/2); for (auto& s:v) s=uint16_t(0x2000+rng()%0x1000); upload(c,scales,v.data(),scales.size()); }
  const auto add=[&](ZeBatch& b,const Qwen4ZeKernel& k,uint32_t rows,uint32_t group,uint32_t l,uint32_t m) {
    test_ok(b.add("down",k.kernel,{(N+rows-1)/rows,1,1},{group,1,1},
        {x,ZeArg(words,l*word_bytes),ZeArg(scales,l*scale_bytes),ZeArg(y,l*y_bytes),u(K),u(N),u(m)}));
  };
  for (uint32_t m=1;m<=M;++m) {
    auto a_batch=test_value(ZeBatch::create(c,L)), b_batch=test_value(ZeBatch::create(c,L));
    for (uint32_t l=0;l<L;++l) { add(a_batch,old_kernel,8,128,l,m); add(b_batch,new_kernel,32,64,l,m); }
    test_ok(a_batch.prepare()); test_ok(b_batch.prepare());
    for (int seed=0;seed<6;++seed) {
      std::vector<float> v(size_t(M)*K); for (auto& f:v) f=unit()*(seed%3==1?3000.f:seed%3==2?1e-4f:1.f);
      upload(c,x,v.data(),x.size());
      const std::vector<uint8_t> guard(y.size(),0xcd);
      upload(c,y,guard.data(),y.size()); test_ok(a_batch.run());
      const auto want=read(c,y);
      upload(c,y,guard.data(),y.size()); test_ok(b_batch.run());
      const auto got=read(c,y);
      size_t wrong=0,written=0;
      for (size_t i=0;i<want.size();++i) { wrong+=got[i]!=want[i]; written+=want[i]!=0xcd; }
      if (wrong || !written) { std::printf("m %u seed %d WRONG (%zu bytes differ, %zu written)\n",m,seed,wrong,written); return 1; }
    }
    if (!rounds) continue;
    std::vector<double> a,b;
    for (int r=0;r<rounds+3;++r) for (int q=0;q<2;++q) {
      const int j=(q+r)&1; ZeBatch& batch=j?b_batch:a_batch;
      test_ok(batch.run(true));
      const auto t=test_value(batch.timings());
      if (r>=3) (j?b:a).push_back(t.total_ms*1000/L);
    }
    std::ranges::sort(a); std::ranges::sort(b);
    const size_t mid=a.size()/2, low=a.size()/10, high=a.size()*9/10;
    std::printf("m %u same bits; us a layer: old %.3f (%.3f-%.3f), new %.3f (%.3f-%.3f), speed %.3f\n",
                m,a[mid],a[low],a[high],b[mid],b[low],b[high],a[mid]/b[mid]);
  }
  return 0;
}

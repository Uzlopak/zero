// cvt ROUNDS NAME=DIR...: GPU time of 30 conv layers in a row, own taps and history, shared x and y, as the engine runs them.
// With PLAIN=1 the wall time of the plain list instead: the timed list's event after each dispatch writes the caches
// back, which overstates the stores of data that fits the L2.
//   g++ -std=c++23 -O2 -fno-exceptions -Isrc studio/conv/timing/layers.cpp build/libqwen4_ze.a build/libzero_ze.a \
//     build/libzero_core.a build/librapidyaml.a -lze_loader -o build/conv-layers
#include "runner/kernel.hpp"
#include "runner/test_support.hpp"
#include "ze/arena.hpp"
#include "ze/batch.hpp"
#include <algorithm>
#include <chrono>
#include <cstdio>
#include <cstring>
#include <string>
using namespace zero;
int main(int argc,char** argv) {
  auto context=test_value(ZeContext::create()); auto& c=*context; const int R=atoi(argv[1]);
  std::vector<std::string> names; std::vector<Qwen4ZeKernel> k;
  for (int i=2;i<argc;++i) { std::string s=argv[i]; auto p=s.find('='); names.push_back(s.substr(0,p)); k.push_back(test_value(Qwen4ZeKernel::load(c,s.substr(p+1),"conv"))); }
  constexpr uint32_t H=64,L=30; std::mt19937 rng(5); const auto u=[](uint32_t v){return ZeArg::u32(v);};
  const char* env=getenv("T"); std::vector<uint32_t> Ts{1,2,3,4,8,64,256,1024}; if (env) Ts={uint32_t(atoi(env))};
  const uint32_t M=*std::ranges::max_element(Ts);
  const bool plain=getenv("PLAIN");
  auto w=test_value(ZeBuffer::create(c,size_t(L)*H*2048,ZeMemory::device)), h=test_value(ZeBuffer::create(c,size_t(L)*H*1536,ZeMemory::device));
  auto x=test_value(ZeBuffer::create(c,std::max<size_t>(M*H*512ull,4<<20),ZeMemory::device)), y=test_value(ZeBuffer::create(c,std::max<size_t>(M*H*512ull,4<<20),ZeMemory::device));
  const auto fill=[&](ZeBuffer& b){ const auto n=qwen4_test_noise(rng,b.size()/4,1.f); test_ok(c.copy(b.data<char>(),n.data(),b.size())); };
  fill(w); fill(h); fill(x);
  std::printf("%6s","tokens"); for (auto& n:names) std::printf(" %18s",n.c_str()); std::printf("   (us a layer, speed against the first)\n");
  for (uint32_t T:Ts) {
    const auto step=qwen4_test_upload(c,std::vector<uint32_t>{0,T,897988541,0});
    std::vector<ZeBatch> b; std::vector<std::vector<double>> ms(k.size());
    for (auto& q:k) { b.push_back(test_value(ZeBatch::create(c,L)));
      for (uint32_t l=0;l<L;++l) test_ok(b.back().add("conv",q.kernel,{getenv("HEADS_RUN")?uint32_t(atoi(getenv("HEADS_RUN"))):H,1,1},{128,1,1},{x,ZeArg(w,size_t(l)*H*2048),y,ZeArg(h,size_t(l)*H*1536),step,u(H),u(getenv("EXTRA")?uint32_t(atoi(getenv("EXTRA"))):H/2),u(0)},true));
      test_ok(b.back().prepare()); }
    const int r2=T>=256?std::max(6,R/8):R;
    for (int r=0;r<r2+4;++r) for (size_t q=0;q<k.size();++q) {
      const size_t j=(q+r)%k.size(); double us=0;
      if (plain) {  // wall time of the plain list, after one run that warms the caches and the clock
        test_ok(b[j].run()); const auto start=std::chrono::steady_clock::now(); test_ok(b[j].run());
        us=std::chrono::duration<double,std::micro>(std::chrono::steady_clock::now()-start).count();
      } else { test_ok(b[j].run(true)); us=test_value(b[j].timings()).total_ms*1000; }
      if (r>=4) ms[j].push_back(us/L);
    }
    for (auto& v:ms) std::ranges::nth_element(v,v.begin()+v.size()/2);
    std::printf("%6u",T); for (auto& v:ms) std::printf(" %9.2f (%.3f)",v[v.size()/2],ms[0][ms[0].size()/2]/v[v.size()/2]); std::printf("\n"); std::fflush(stdout);
  }
}

// The prompt router through dense_bf16_prefill against moe_router_batch: the bits of y, then the time of 16 layers with
// their own weights and activations. The router's weights are BF16, as the engine stores them for Qwen4.
//   check [KERNELS_DIR] [ROUNDS] [TOKENS...]   (TOKENS: the sizes to time; multiples of 8)
// Compile against the engine libraries as any test program, and run under the GPU locks other sessions use.
#include "runner/test_support.hpp"
#include "ze/batch.hpp"
#include <algorithm>
#include <chrono>
#include <cstdio>
#include <cstring>
using namespace zero;

int main(int argc,char** argv) {
  const std::string dir=argc>1?argv[1]:"build/ze";
  const int rounds=argc>2?std::atoi(argv[2]):30;
  constexpr uint32_t K=2048, N=256, L=16, M=1024, high=0x80000000u;
  auto ctx=test_value(ZeContext::create());
  auto& c=*ctx;
  auto load=[&](const char* name) {
    auto module=test_value(ZeModule::load(c,dir+"/"+name+".bin"));
    auto kernel=test_value(module.kernel(name));
    return std::pair(std::move(module),std::move(kernel));
  };
  const auto router=load("moe_router_batch"),dense=load("dense_bf16_prefill");
  auto raw=[&](size_t bytes){return test_value(ZeBuffer::create(c,bytes,ZeMemory::device));};
  const auto u=[](uint32_t v){return ZeArg::u32(v);};

  // Magnitudes spread over many powers of two, so that another order of the additions changes the bits.
  std::mt19937 rng(7);
  auto wide=[&]{ return float(int(rng()%2001)-1000)/1000.f*float(1u<<(rng()%12))/64.f; };
  std::vector<uint16_t> vw(size_t(L)*N*K);
  for(auto& v:vw) { const float f=wide(); uint32_t b; std::memcpy(&b,&f,4); v=uint16_t(b>>16); }
  std::vector<float> vx(size_t(L)*M*K);
  for(auto& v:vx) v=wide();
  const auto w=raw(vw.size()*2), x=raw(vx.size()*4), y=raw(size_t(M)*N*4);
  test_ok(c.copy(w.data<char>(),vw.data(),vw.size()*2));
  test_ok(c.copy(x.data<char>(),vx.data(),vx.size()*4));

  auto record=[&](ZeBatch& batch,bool use_dense,uint32_t m,uint32_t layer) {
    const size_t x_at=size_t(layer)*M*K*4, w_at=size_t(layer)*N*K*2;
    if(!use_dense) {
      test_ok(batch.add("router",router.second,{(N+15)/16,m/8,1},{128,1,1},
          {ZeArg(x,x_at),ZeArg(w,w_at),y,u(m),u(K),u(N|high),u(N)}));
      return;
    }
    // As prefill_record.cpp records the other BF16 projections: slices of 512 tokens.
    for(uint32_t at=0;at<m;at+=512) {
      const uint32_t slice=std::min(m-at,512u);
      test_ok(batch.add("dense",dense.second,{(slice+3)/4,(N+63)/64,1},{64,1,1},
          {ZeArg(x,x_at+size_t(at)*K*4),ZeArg(w,w_at),ZeArg(y,size_t(at)*N*4),u(slice),u(K),u(N)}));
    }
  };

  int failures=0;
  std::vector<float> a(size_t(M)*N), b(size_t(M)*N);
  for(uint32_t m:{8u,16u,40u,64u,128u,256u,512u,520u,1024u}) {
    size_t differ=0, compared=0, plain_differs=0;
    for(uint32_t layer=0;layer<3;++layer) {
      for(bool use_dense:{false,true}) {
        const std::vector<float> guard(a.size(),-7.f);
        test_ok(c.copy(y.data<char>(),guard.data(),guard.size()*4));
        auto batch=test_value(ZeBatch::create(c,4));
        record(batch,use_dense,m,layer);
        test_ok(batch.prepare());
        test_ok(batch.run());
        test_ok(c.copy((use_dense?b:a).data(),y.data<char>(),a.size()*4));
      }
      for(size_t i=0;i<a.size();++i) differ+=std::memcmp(&a[i],&b[i],4)!=0;
      compared+=size_t(m)*N;
      // The data must tell orders apart: a plain sum in channel order has to differ from the kernel somewhere.
      for(uint32_t t=0;t<m && t<4;++t)
        for(uint32_t r=0;r<N;++r) {
          float sum=0;
          for(uint32_t i=0;i<K;++i) {
            const uint32_t bits=uint32_t(vw[(size_t(layer)*N+r)*K+i])<<16; float wv; std::memcpy(&wv,&bits,4);
            sum+=wv*vx[(size_t(layer)*M+t)*K+i];
          }
          plain_differs+=std::memcmp(&sum,&a[size_t(t)*N+r],4)!=0;
        }
    }
    printf("m=%-5u %zu of %zu words differ, rows and guard alike (a plain-order sum differs in %zu)\n",m,differ,compared,plain_differs);
    failures+=differ!=0 || plain_differs==0;
  }

  std::vector<uint32_t> timed{8,64,128,256,512,1024};
  if(argc>3) { timed.clear(); for(int i=3;i<argc;++i) timed.push_back(uint32_t(std::atoi(argv[i]))); }
  for(uint32_t m:timed) {
    double us[2][8];
    constexpr int passes=4;
    for(int pass=0;pass<passes;++pass)
      for(int which=0;which<2;++which) {
        const bool use_dense=(pass&1)?!which:which;
        auto batch=test_value(ZeBatch::create(c,L*2));
        for(uint32_t layer=0;layer<L;++layer) record(batch,use_dense,m,layer);
        test_ok(batch.prepare());
        test_ok(batch.run());
        std::vector<double> times;
        for(int r=0;r<rounds;++r) {
          const auto start=std::chrono::steady_clock::now();
          test_ok(batch.run());
          times.push_back(std::chrono::duration<double,std::micro>(std::chrono::steady_clock::now()-start).count()/L);
        }
        std::ranges::sort(times);
        us[use_dense][pass]=times[times.size()/2];
      }
    for(int which=0;which<2;++which) std::sort(us[which],us[which]+passes);
    printf("m=%-5u router %7.1f-%7.1f us  dense %7.1f-%7.1f us  a layer\n",m,us[0][0],us[0][passes-1],us[1][0],us[1][passes-1]);
  }
  printf("%s\n",failures?"FAILED":"same bits");
  return failures?1:0;
}

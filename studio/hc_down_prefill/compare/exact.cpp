// Errors of the kernels against the exact result: exact TOKENS RUNS DATA KERNEL_FOLDER... A folder name with "dpasw" gets one group of 32 threads per
// 32 tokens. DATA is `noise`, `stream` (activations as the engine sends them: one size a stream, norm = 1 / RMS) or `studio` (the sizes
// of the studio cases: sums up to 60,000, so a result near zero carries the rounding of large terms).
// The exact sums are double; a product of FP32, Q8, FP16 and FP32 has at most 67 bits, so they are off by less than 1e-15.
#include "runner/kernel.hpp"
#include "runner/test_support.hpp"
#include "ze/arena.hpp"
#include "ze/batch.hpp"
#include <algorithm>
#include <cmath>
#include <cstdio>
#include <cstring>
#include <stdfloat>
#include <string>
#include <thread>
using namespace zero;
constexpr uint32_t kRows=260, kCols=8192;
struct Deviation { double worst=0, squares=0, size=0, own=0; size_t bad=0; };
int main(int argc,char** argv) {
  test_require(argc>4,"exact TOKENS RUNS noise|stream|studio KERNEL_FOLDER..."); const uint32_t m=atoi(argv[1]), runs=atoi(argv[2]); const bool stream=!strcmp(argv[3],"stream"), studio=!strcmp(argv[3],"studio");
  auto context=test_value(ZeContext::create()); auto& c=*context; auto arena=test_value(ZeArena::create(c)); std::mt19937 rng(m+7);
  auto x=qwen4_test_noise(rng,size_t(m)*kCols,1.f); std::vector<float> norms(m*4), want(size_t(m)*kRows); std::vector<int8_t> q(size_t(264)*kCols); std::vector<std::float16_t> s(264*256);
  for (auto& b:q) b=int8_t(rng()); std::uniform_real_distribution<float> scale(5e-4f,2e-3f), size(-7.f,5.f); for (auto& v:s) v=std::float16_t(scale(rng));
  if (stream) for (uint32_t t=0;t<m;++t) for (uint32_t st=0;st<4;++st) { const float k=std::exp2(size(rng)); double sq=0; float* v=&x[size_t(t)*kCols+st*2048];
      for (int i=0;i<2048;++i) { v[i]*=k*(i%509==7?40.f:1.f); sq+=double(v[i])*v[i]; } norms[t*4+st]=float(1/std::sqrt(sq/2048+1e-6)); }
  else norms=qwen4_test_noise(rng,m*4,1.f);
  if (studio) { std::uniform_real_distribution<float> wide(-4.f,4.f), size4(.0625f,4.f); for (auto& v:x) v=wide(rng); for (auto& v:norms) v=wide(rng); for (auto& v:s) v=std::float16_t((rng()&1?-1.f:1.f)*size4(rng)); }
  const auto row_sums=[&](uint32_t from,uint32_t to) { for (uint32_t t=from;t<to;++t) for (uint32_t r=0;r<kRows;++r) { double total=0;
      for (uint32_t st=0;st<4;++st) { double sum=0; for (uint32_t b=0;b<64;++b) { double block=0; const uint32_t first=st*2048+b*32; for (uint32_t i=0;i<32;++i) { const uint32_t ch=first+i, in=ch%2048;
            block+=double(q[size_t(r)*kCols+ch])*x[size_t(t)*kCols+st*2048+in/128*128+in%16*8+in%128/16]; } sum+=block*double(float(s[r*256+first/32])); } total+=sum*norms[t*4+st]; }
      const double v=total*.25; want[size_t(t)*kRows+r]=float(v); } };
  std::vector<std::thread> pool; const uint32_t part=(m+15)/16; for (uint32_t t=0;t<m;t+=part) pool.emplace_back(row_sums,t,std::min(m,t+part)); for (auto& t:pool) t.join();
  const auto put=[&](const void* p,size_t bytes) { auto b=test_value(arena.take(bytes)); test_ok(c.copy(b.data<char>(),p,bytes)); return b; };
  std::vector<float> y(size_t(m)*kRows+4*kRows,7.f), got(y.size()), first, previous; const auto px=put(x.data(),x.size()*4), pn=put(norms.data(),norms.size()*4), pq=put(q.data(),q.size()), ps=put(s.data(),s.size()*2), py=put(y.data(),y.size()*4);
  for (int a=4;a<argc;++a) { const std::string dir=argv[a]; const bool one=dir.find("dpasw")!=std::string::npos; test_require(one || m%8==0,"the short kernel hangs the GPU unless the tokens are a multiple of 8"); auto k=test_value(Qwen4ZeKernel::load(c,dir,"hc_down_prefill")); auto b=test_value(ZeBatch::create(c,1));
    test_ok(b.add("d",k.kernel,{one?1u:33u,(m+31)/32,1},{one?256u:128u,1,1},{px,pn,pq,ps,py,ZeArg::u32(m),py,ZeArg::u32(0)})); test_ok(b.prepare()); size_t changed=0; Deviation gate,rank;
    for (uint32_t r=0;r<runs;++r) { test_ok(c.copy(py.data<char>(),y.data(),y.size()*4)); test_ok(b.run()); test_ok(c.copy(got.data(),py.data<char>(),got.size()*4)); if (!r) first=got; changed+=memcmp(got.data(),first.data(),got.size()*4)!=0; }
    for (size_t i=0;i<want.size();++i) { const double v=want[i], e=i%kRows<256?v/(1+std::exp(-v)):v; Deviation& z=i%kRows<256?rank:gate; const double d=std::fabs(got[i]-e); if (!(d<1e-3*(1+std::fabs(e)) || (studio && d<1e-1))) { if (z.bad++<4) std::printf("  token %zu row %zu: %g, exact %g\n",i/kRows,i%kRows,got[i],e); }
      else { z.worst=std::max(z.worst,d); z.squares+=d*d; z.own=std::max(z.own,d/std::max(1.,std::fabs(e))); } z.size+=e*e; }
    if (!previous.empty()) { size_t other=0; for (size_t i=0;i<want.size();++i) other+=std::memcmp(&previous[i],&first[i],4)!=0; std::printf("  %zu of %zu values differ from the kernel before\n",other,want.size()); } previous=first;
    bool tail=true; for (size_t i=want.size();i<got.size();++i) tail&=got[i]==7.f;
    const double n=double(want.size())/kRows; std::printf("%-44s %u tokens, runs that changed %zu, %s; rank rows: rms error %.2e of the rms value, worst %.2e, studio measure %.1e, wrong %zu; gate rows: %.2e, worst %.2e, studio measure %.1e, wrong %zu\n",dir.c_str(),m,changed,tail?"nothing written past the end":"WROTE PAST THE END",
      std::sqrt(rank.squares/rank.size),rank.worst/std::sqrt(rank.size/(n*256)),rank.own,rank.bad,std::sqrt(gate.squares/gate.size),gate.worst/std::sqrt(gate.size/(n*4)),gate.own,gate.bad); }
}

// check ROUNDS SHIPPED_DIR CORRECTED_DIR: moe_q4k_f16 against its version with rounding errors: bits with either input zero, then the time.
// T: tokens (8 routes each). Run from the repository root: routes.txt holds the expert lists of a real 528-token prompt, scaled to T.
#include "layers/dense.hpp"
#include "runner/kernel.hpp"
#include "runner/test_support.hpp"
#include "ze/arena.hpp"
#include "ze/batch.hpp"
#include <algorithm>
#include <bit>
#include <cstdio>
#include <fstream>
#include <sstream>
#include <cstring>
#include <string>
using namespace zero;
int main(int argc,char** argv) {
  auto context=test_value(ZeContext::create()); auto& c=*context; const int R=atoi(argv[1]);
  std::vector<std::string> names{"shipped","corrected"}; std::vector<Qwen4ZeKernel> k; for (int i=2;i<4;++i) k.push_back(test_value(Qwen4ZeKernel::load(c,argv[i],"moe_q4k_f16")));
  constexpr uint32_t N=256,K=512,H=2048,S=8; const uint32_t L=getenv("L")?atoi(getenv("L")):6;
  const uint32_t P=getenv("P")?atoi(getenv("P")):8; // grid y
  std::vector<std::vector<uint32_t>> lists; { std::ifstream f(getenv("ROUTES")?getenv("ROUTES"):"studio/moe_q4k_f16/timing/routes.txt"); std::string line; while (std::getline(f,line)) { std::istringstream i(line); std::vector<uint32_t> v; uint32_t z; while (i>>z) v.push_back(z); if (v.size()==N) lists.push_back(v); } }
  test_require(!lists.empty(),"no route lists");
  std::mt19937 rng(5); const auto u=[](uint32_t v){return ZeArg::u32(v);};
  std::vector<uint32_t> Ts{1024,512,256,128,32,8,2048}; if (getenv("T")) Ts={uint32_t(atoi(getenv("T")))};
  const size_t wb=size_t(N)*H*(K/256)*144; const uint32_t M=*std::ranges::max_element(Ts);
  auto w=test_value(ZeBuffer::create(c,L*wb,ZeMemory::device));
  { std::vector<uint32_t> v(wb/4); for (auto& z:v) z=rng(); for (size_t b=0;b<v.size();b+=288) for (int i=0;i<8;++i) v[b+i]=0x10001000+(rng()&0x03ff03ff);
    for (uint32_t l=0;l<L;++l) test_ok(c.copy(w.data<char>()+l*wb,v.data(),wb)); }
  auto x=test_value(ZeBuffer::create(c,(size_t(M)*S+N*8)*K*2,ZeMemory::device)), y=test_value(ZeBuffer::create(c,size_t(M)*S*H*4,ZeMemory::device));
  { std::vector<uint32_t> v(x.size()/4); for (auto& z:v) z=(rng()&0x83ff83ff)|0x30003000; test_ok(c.copy(x.data<char>(),v.data(),x.size())); }
  auto zero=test_value(ZeBuffer::create(c,x.size(),ZeMemory::device)), low=test_value(ZeBuffer::create(c,x.size(),ZeMemory::device)); test_ok(c.fill_zero(zero.mapped(),zero.size()));
  { std::vector<uint32_t> v(x.size()/4); for (auto& z:v) z=(rng()&0x83ff83ff)|0x04000400; test_ok(c.copy(low.data<char>(),v.data(),x.size())); }
  std::printf("%6s %5s %5s","tokens","used",">32"); for (auto& n:names) std::printf(" %17s",n.c_str()); std::printf("   (us a layer, speed; GB/s of the first)\n");
  for (uint32_t T:Ts) {
    std::vector<uint32_t> cnt(N*L),st(N*L),ord(size_t(N)*T*L); size_t used=0,more=0;
    for (uint32_t l=0;l<L;++l) {
      // Real lists (one line a layer, 528 tokens), scaled to T; every output slot belongs to one entry, ascending in a list.
      std::vector<uint32_t> slots(T*S); for (uint32_t i=0;i<T*S;++i) slots[i]=i; std::ranges::shuffle(slots,rng);
      const auto& real=lists[(l*7+3)%lists.size()]; std::vector<uint32_t> want(N); uint32_t left=T*S;
      for (uint32_t e=0;e<N;++e) { want[e]=std::min({uint32_t(std::floor(double(real[e])*T/528+(rng()%1000)/1000.0)),T,left}); left-=want[e]; }
      for (uint32_t e=0;left;e=(e+1)%N) if (real[e]&&want[e]<T) { ++want[e]; --left; }
      size_t from=0; for (uint32_t e=0;e<N;++e) { cnt[l*N+e]=want[e]; std::copy_n(slots.begin()+from,want[e],ord.begin()+(size_t(l)*N+e)*T); from+=want[e];
        std::sort(ord.begin()+(size_t(l)*N+e)*T,ord.begin()+(size_t(l)*N+e)*T+want[e]); }
      uint32_t at=0; for (uint32_t e=0;e<N;++e) { st[l*N+e]=at; at+=(cnt[l*N+e]+7)/8*8; used+=cnt[l*N+e]>0; more+=cnt[l*N+e]>32; } }
    auto cb=qwen4_test_upload(c,cnt), sb=qwen4_test_upload(c,st), ob=qwen4_test_upload(c,ord);
    std::vector<ZeBatch> b; std::vector<std::vector<double>> ms(k.size());
    const auto run=[&](size_t q,const ZeBuffer& values,const ZeBuffer& errors) { auto z=test_value(ZeBatch::create(c,L));
      for (uint32_t l=0;l<L;++l) 
        { if (q) test_ok(z.add("q",k[q].kernel,{qwen4_q4k_f16_groups(T),P,N},{64,1,1},{values,ZeArg(w,l*wb),ZeArg(cb,l*N*4),ZeArg(ob,size_t(l)*N*T*4),ZeArg(sb,l*N*4),y,u(K),u(H),u(T),errors})); else test_ok(z.add("q",k[q].kernel,{qwen4_q4k_f16_groups(T),P,N},{64,1,1},{values,ZeArg(w,l*wb),ZeArg(cb,l*N*4),ZeArg(ob,size_t(l)*N*T*4),ZeArg(sb,l*N*4),y,u(K),u(H),u(T)})); } test_ok(z.prepare()); return z; };
    const auto bits=[&](size_t q,const ZeBuffer& values,const ZeBuffer& errors) { auto z=run(q,values,errors); std::vector<uint32_t> o(y.size()/4,0x7fc01234); test_ok(c.copy(y.data<char>(),o.data(),y.size())); test_ok(z.run()); test_ok(c.copy(o.data(),y.data<char>(),y.size())); return o; };
    const auto want=bits(0,x,zero); const auto differ=[&](const std::vector<uint32_t>& o) { size_t n=0; for (size_t i=0;i<o.size();++i) n+=o[i]!=want[i]; return n; };
    std::printf("bits: errors zero %zu differ, values zero %zu differ; with errors %zu of %zu values change\n",differ(bits(1,x,zero)),differ(bits(1,zero,x)),differ(bits(1,x,low)),size_t(T)*S*H);
    if (getenv("SHOW")) for (const auto& o:{want,bits(1,x,zero),bits(1,zero,x),bits(1,x,low)}) { size_t same=0; for (size_t i=0;i<want.size();++i) same+=o[i]==0x7fc01234; std::printf("untouched %zu:",same); for (size_t i:{0ul,1ul,8ul,2048ul,100000ul,300000ul}) std::printf(" %.7g",double(std::bit_cast<float>(o[i]))); std::puts(""); }
    b.push_back(run(0,x,low)); b.push_back(run(1,x,low));
    for (int r=0;r<R+2;++r) for (size_t q=0;q<k.size();++q) { const size_t j=(q+r)%k.size(); test_ok(b[j].run(true)); if (r>=2) ms[j].push_back(test_value(b[j].timings()).total_ms*1000/L); }
    for (auto& v:ms) std::ranges::nth_element(v,v.begin()+v.size()/2);
    const double bytes=double(used)/L*H*288+double(T)*S*(K*2+H*4), t0=ms[0][ms[0].size()/2];
    std::printf("%6u %5zu %5zu",T,used/L,more/L); for (auto& v:ms) std::printf(" %9.1f (%.3f)",v[v.size()/2],t0/v[v.size()/2]); std::printf("   %.1f GB/s (%.0f MB)\n",bytes/t0/1000,bytes/1e6); std::fflush(stdout);
  }
}

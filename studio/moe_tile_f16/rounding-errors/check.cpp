// check ROUNDS SHIPPED_DIR CORRECTED_DIR: moe_tile_f16 against its version that also writes the rounding errors. Every word of both outputs is
// compared with the CPU's, then the time. T: tokens (8 routes each). Run from the repository root: routes.txt holds the expert lists of a real
// 528-token prompt, scaled to T. CAP: list capacity, 1,024 in the engine's recording for prompt pieces.
#include "runner/kernel.hpp"
#include "runner/test_support.hpp"
#include "ze/arena.hpp"
#include "ze/batch.hpp"
#include <algorithm>
#include <cmath>
#include <cstdio>
#include <cstring>
#include <fstream>
#include <sstream>
#include <string>
using namespace zero;
int main(int argc,char** argv) {
  test_require(argc==4,"check ROUNDS SHIPPED CORRECTED"); auto context=test_value(ZeContext::create()); auto& c=*context; const int R=atoi(argv[1]);
  std::vector<Qwen4ZeKernel> k; for (int i=2;i<4;++i) k.push_back(test_value(Qwen4ZeKernel::load(c,argv[i],"moe_tile_f16")));
  constexpr uint32_t N=256,K=2048,S=8; const uint32_t L=getenv("L")?atoi(getenv("L")):3; std::mt19937 rng(5); const auto u=[](uint32_t v){return ZeArg::u32(v);};
  std::vector<std::vector<uint32_t>> lists; { std::ifstream f("studio/moe_q4k_f16/timing/routes.txt"); std::string line; while (std::getline(f,line)) { std::istringstream i(line); std::vector<uint32_t> v; uint32_t z; while (i>>z) v.push_back(z); if (v.size()==N) lists.push_back(v); } }
  test_require(!lists.empty(),"no route lists");
  std::vector<uint32_t> Ts{1024,512,256,128,32,24,8,2048}; if (getenv("T")) Ts={uint32_t(atoi(getenv("T")))};
  auto arena=test_value(ZeArena::create(c)); const auto device=[&](size_t bytes) { return test_value(arena.take((bytes+63)/64*64)); };
  const auto put=[&](const std::vector<uint32_t>& v) { auto b=device(v.size()*4); test_ok(c.copy(b.data<char>(),v.data(),v.size()*4)); return b; };
  for (uint32_t T:Ts) {
    const uint32_t cap=std::max(T,uint32_t(getenv("CAP")?atoi(getenv("CAP")):T)); std::vector<uint32_t> cnt(N*L),st(N*L),ord(size_t(N)*cap*L); uint32_t top=0;
    for (uint32_t l=0;l<L;++l) { std::vector<uint32_t> slots(T*S); for (uint32_t i=0;i<T*S;++i) slots[i]=i; std::ranges::shuffle(slots,rng);
      const auto& real=lists[(l*7+3)%lists.size()]; uint32_t left=T*S;
      for (uint32_t e=0;e<N;++e) { auto& n=cnt[l*N+e]; n=std::min({uint32_t(double(real[e])*T/528+(rng()%1000)/1000.0),T,left}); left-=n; }
      for (uint32_t e=0;left;e=(e+1)%N) if (real[e]&&cnt[l*N+e]<T) { ++cnt[l*N+e]; --left; }
      size_t from=0; uint32_t at=0; for (uint32_t e=0;e<N;++e) { const auto n=cnt[l*N+e]; auto* o=ord.data()+(size_t(l)*N+e)*cap; std::copy_n(slots.begin()+from,n,o); std::sort(o,o+n); from+=n; st[l*N+e]=at; at+=(n+7)/8*8; } top=std::max(top,at); }
    auto cb=put(cnt), sb=put(st), ob=put(ord); std::vector<uint32_t> xs(size_t(T)*K); { std::normal_distribution<float> g; for (auto& v:xs) { const float f=g(rng)*(rng()%64?1.f:1e-3f); std::memcpy(&v,&f,4); } }
    auto x=put(xs), y=device(size_t(top)*K*2+4096), ye=device(size_t(top)*K*2+4096); const std::vector<uint32_t> clean(y.size()/4,0x4712abcd);
    const auto batch=[&](size_t q,uint32_t layers) { auto z=test_value(ZeBatch::create(c,layers));
      for (uint32_t l=0;l<layers;++l) { const std::array<uint32_t,3> grid{N,(cap+7)/8,1}, group{64,1,1}; const ZeArg n(cb,l*N*4), o(ob,size_t(l)*N*cap*4), s(sb,l*N*4);
        if (q) test_ok(z.add("q",k[q].kernel,grid,group,{x,x,n,o,s,y,u(K),u(cap),u(S),u(0),ye},true)); else test_ok(z.add("q",k[q].kernel,grid,group,{x,x,n,o,s,y,u(K),u(cap),u(S),u(0)},true)); }
      test_ok(z.prepare()); return z; };
    // The CPU's tiles of layer 0, half-word 2 * (128 step + 64 half + 8 lane + pair) + parity of the tile.
    std::vector<uint32_t> want(clean), low(clean); auto* H=reinterpret_cast<_Float16*>(want.data()); auto* E=reinterpret_cast<_Float16*>(low.data()); const auto* X=reinterpret_cast<const float*>(xs.data());
    for (uint32_t e=0;e<N;++e) for (uint32_t i=0;i<(cnt[e]+7)/8*8;++i) { const float* row=X+size_t(ord[size_t(e)*cap+std::min(i,cnt[e]-1)]/S)*K; const size_t base=size_t(st[e]+i/8*8)*K;
      for (size_t ch=0;ch<K;++ch) { const size_t w=base+(ch/32*128+ch/16%2*64+i%8*8+ch%16/2)*2+ch%2; const auto h=_Float16(row[ch]); H[w]=h; E[w]=_Float16(row[ch]-float(h)); } }
    const auto differ=[](const std::vector<uint32_t>& a,const std::vector<uint32_t>& b) { size_t n=0; for (size_t i=0;i<a.size();++i) n+=a[i]!=b[i]; return n; };
    size_t bad[3]{}; for (int q=0;q<2;++q) { std::vector<uint32_t> o(clean),e(clean); test_ok(c.copy(y.data<char>(),clean.data(),y.size())); test_ok(c.copy(ye.data<char>(),clean.data(),ye.size())); auto z=batch(q,1); test_ok(z.run());
      test_ok(c.copy(o.data(),y.data<char>(),y.size())); test_ok(c.copy(e.data(),ye.data<char>(),ye.size())); bad[q]=differ(o,want); if (q) bad[2]=differ(e,low);
      if (getenv("SHOW") && bad[q]) { size_t word[8]{},step[8]{},entry[8]{}; int shown=0; for (size_t i=0;i<o.size();++i) if (o[i]!=want[i]) { ++word[i%8]; ++step[i/128%8]; ++entry[i/8%8]; if (shown++<6) std::printf("  word %zu: %08x, CPU %08x\n",i,o[i],want[i]); }
        std::printf("  wrong by word of a register:"); for (auto n:word) std::printf(" %zu",n); std::printf("; by thread:"); for (auto n:step) std::printf(" %zu",n); std::printf("; by entry:"); for (auto n:entry) std::printf(" %zu",n); std::printf("\n"); } }
    std::printf("%u tokens: words unlike the CPU's: shipped %zu, new %zu, its errors %zu of %zu\n",T,bad[0],bad[1],bad[2],want.size());
    if (!R) continue;
    std::vector<ZeBatch> b; for (size_t q:{0,1,0,1}) b.push_back(batch(q,L)); std::vector<std::vector<double>> ms(4);
    for (int r=0;r<R+2;++r) for (size_t q=0;q<4;++q) { const size_t j=(q+r)%4; test_ok(b[j].run(true)); if (r>=2) ms[j].push_back(test_value(b[j].timings()).total_ms*1000/L); }
    double t0=0; std::printf("  us a layer (shipped, new, shipped, new):"); for (auto& v:ms) { std::ranges::nth_element(v,v.begin()+v.size()/2); const double t=v[v.size()/2]; if (t0==0) t0=t; std::printf(" %.0f (%.3f)",t,t0/t); }
    std::printf("; writes %.1f and %.1f GB/s\n",double(top)*K*2/t0/1000,double(top)*K*4/ms[1][ms[1].size()/2]/1000); std::fflush(stdout);
  }
}

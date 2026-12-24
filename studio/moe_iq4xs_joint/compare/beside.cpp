// beside ROUNDS SHIPPED_DIR VARIANT_DIR [T]: moe_iq4xs_joint on the expert lists of a real prompt, scaled to T tokens. Each dispatch of the variant has
// two small projections running beside it, without a barrier; every output word is compared with the shipped kernel's. Run from the repository root.
#include "runner/kernel.hpp"
#include "runner/test_support.hpp"
#include "ze/arena.hpp"
#include "ze/batch.hpp"
#include <algorithm>
#include <cstdio>
#include <cstring>
#include <fstream>
#include <sstream>
#include <string>
using namespace zero;
int main(int argc,char** argv) {
  test_require(argc>=4,"beside ROUNDS SHIPPED VARIANT [T]"); auto context=test_value(ZeContext::create()); auto& c=*context; const int R=atoi(argv[1]); constexpr uint32_t N=256,K=2048,W=512,S=8,L=4;
  auto old=test_value(Qwen4ZeKernel::load(c,argv[2],"moe_iq4xs_joint")), now=test_value(Qwen4ZeKernel::load(c,argv[3],"moe_iq4xs_joint")), small=test_value(Qwen4ZeKernel::load(c,argv[2],"dense_proj_q8_m8"));
  std::vector<std::vector<uint32_t>> lists; { std::ifstream f("studio/moe_q4k_f16/timing/routes.txt"); std::string line; while (std::getline(f,line)) { std::istringstream i(line); std::vector<uint32_t> v; uint32_t z; while (i>>z) v.push_back(z); if (v.size()==N) lists.push_back(v); } }
  test_require(!lists.empty(),"no route lists"); std::mt19937 rng(11); const auto u=[](uint32_t v){return ZeArg::u32(v);};
  auto arena=test_value(ZeArena::create(c)); const auto device=[&](size_t bytes) { return test_value(arena.take((bytes+63)/64*64)); };
  const auto put=[&](const auto& v) { auto b=device(v.size()*sizeof(v[0])); test_ok(c.copy(b.template data<char>(),v.data(),v.size()*sizeof(v[0]))); return b; };
  const size_t wb=size_t(N)*W*K/256*136; std::vector<ZeBuffer> weights; for (int q=0;q<2;++q) { std::vector<uint32_t> v(wb/4); for (auto& z:v) z=rng();
    for (size_t b=0;b<v.size();b+=1088) for (int h=0;h<4;++h) for (int i=0;i<4;++i) { const _Float16 d[2]={_Float16(1.5e-5*(1+rng()%8)),_Float16(1.5e-5*(1+rng()%8))}; std::memcpy(&v[b+h*16+i],d,4); } weights.push_back(put(v)); }
  // Bytes in any order will do for the two small projections beside it.
  std::vector<uint8_t> qb(size_t(64)*K); for (auto& b:qb) b=uint8_t(rng()); auto words=put(qb); std::vector<_Float16> qs(size_t(64)*K/8,_Float16(0.001f)); auto scales=put(qs); std::vector<float> f(size_t(8)*K,0.5f); auto in=put(f), side=device(2*8*64*4);
  std::vector<uint32_t> Ts{8,40,128,520,1024}; if (argc>4) Ts={uint32_t(atoi(argv[4]))}; size_t bad=0,all=0;
  for (uint32_t T:Ts) {
    std::vector<uint32_t> cnt(N*L),st(N*L); uint32_t top=0;
    for (uint32_t l=0;l<L;++l) { const auto& real=lists[(l*7+3)%lists.size()]; uint32_t left=T*S; for (uint32_t e=0;e<N;++e) { auto& n=cnt[l*N+e]; n=std::min({uint32_t(double(real[e])*T/528+(rng()%1000)/1000.0),T,left}); left-=n; }
      for (uint32_t e=0;left;e=(e+1)%N) if (real[e]&&cnt[l*N+e]<T) { ++cnt[l*N+e]; --left; } uint32_t at=0; for (uint32_t e=0;e<N;++e) { st[l*N+e]=at; at+=(cnt[l*N+e]+7)/8*8; } top=std::max(top,at); }
    auto cb=put(cnt), sb=put(st); std::vector<_Float16> xs(size_t(top)*K); { std::normal_distribution<float> g; for (auto& v:xs) v=_Float16(g(rng)); } auto x=put(xs); const size_t out=size_t(top)*W*2; auto y=device(out*L); std::vector<uint32_t> clean(out*L/4,0x4712abcd);
    const auto batch=[&](Qwen4ZeKernel& k,bool beside) { auto z=test_value(ZeBatch::create(c,L*3)); for (uint32_t l=0;l<L;++l) {
      if (beside) for (uint32_t h=0;h<2;++h) test_ok(z.add("small",small.kernel,{4,1,1},{128,1,1},{in,ZeArg(words,size_t(h)*32*K),ZeArg(scales,size_t(h)*32*K/8),ZeArg(side,size_t(h)*8*64*4),u(K),u(32),u(8)},false));
      test_ok(z.add("joint",k.kernel,{(T+63)/64,W/32,N},{32,1,1},{x,weights[0],ZeArg(cb,l*N*4),weights[1],ZeArg(sb,l*N*4),ZeArg(y,l*out),u(K),u(W),u(T)},true)); } test_ok(z.prepare()); return z; };
    std::vector<uint32_t> want(clean),got(clean); const auto run=[&](ZeBatch& z,std::vector<uint32_t>& o) { test_ok(c.copy(y.data<char>(),clean.data(),out*L)); test_ok(z.run()); test_ok(c.copy(o.data(),y.data<char>(),out*L)); };
    auto a=batch(old,false), b=batch(now,true); run(a,want); size_t wrong=0;
    for (int r=0;r<R;++r) { run(b,got); for (uint32_t l=0;l<L;++l) { ++all; const size_t w=out/4; if (std::memcmp(&got[l*w],&want[l*w],out)) { ++wrong; if (wrong<4) { size_t n=0; for (size_t i=0;i<w;++i) n+=got[l*w+i]!=want[l*w+i]; std::printf("round %d layer %u: %zu words\n",r,l,n); } } } }
    std::printf("%u tokens: %zu of %zu dispatches differ\n",T,wrong,size_t(R)*L); std::fflush(stdout); bad+=wrong;
  }
  std::printf("%zu of %zu dispatches differ\n",bad,all); return bad?1:0;
}

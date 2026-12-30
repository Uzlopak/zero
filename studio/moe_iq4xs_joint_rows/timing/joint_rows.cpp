// joint_rows ROUNDS OLD_DIR NEW_DIR, run from the repository root: GPU time a layer of moe_iq4xs_joint_rows with the expert
// counts of real prompts, old, new, old, new, and a bit compare. TOKENS="64 1024" picks the sizes; EMPTY=1 zeroes every
// count, which leaves only what starting the grid costs; GX=N overrides the grid's first dimension; WIDE=1 gives NEW_DIR's
// kernel groups of 64 lanes.
#include "runner/kernel.hpp"
#include "runner/test_support.hpp"
#include "ze/arena.hpp"
#include "ze/batch.hpp"
#include <algorithm>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <fstream>
#include <random>
#include <sstream>
#include <string>
using namespace zero;
int main(int argc,char** argv) {
  test_require(argc==4,"joint_rows ROUNDS OLD NEW");
  auto context=test_value(ZeContext::create()); auto& c=*context;
  const int rounds=atoi(argv[1]);
  std::vector<Qwen4ZeKernel> k;
  for (const int i:{2,3,2,3}) k.push_back(test_value(Qwen4ZeKernel::load(c,argv[i],"moe_iq4xs_joint_rows")));
  auto arena=test_value(ZeArena::create(c));
  std::mt19937 rng(5);
  std::vector<uint32_t> junk(4u<<20);
  for (auto& v:junk) v=rng()&0xafffafffu;   // finite as FP16
  const auto noise=[&](size_t bytes) {
    bytes=(bytes+63)/64*64; auto b=test_value(arena.take(bytes));
    for (size_t at=0;at<bytes;at+=junk.size()*4-64*17) test_ok(c.copy(b.data<char>()+at,junk.data(),std::min(junk.size()*4,bytes-at)));
    return b;
  };
  const auto put=[&](const std::vector<uint32_t>& v) {
    auto b=test_value(arena.take(std::max<size_t>(64,v.size()*4))); test_ok(c.copy(b.data<char>(),v.data(),v.size()*4)); return b;
  };
  constexpr uint32_t N=256,L=2,hidden=2048,width=512;
  const size_t wb=size_t(N)*width*8*136;
  std::vector<std::vector<uint32_t>> real;
  { std::ifstream f("studio/moe_q4k_f16/timing/routes.txt"); std::string line;
    while (std::getline(f,line)) { std::istringstream in(line); std::vector<uint32_t> v; uint32_t z; while (in>>z) v.push_back(z); if (v.size()==N) real.push_back(v); } }
  test_require(!real.empty(),"routes");
  auto g=noise(wb*L), w=noise(wb*L);
  std::vector<uint32_t> sizes;
  { std::istringstream in(getenv("TOKENS")?getenv("TOKENS"):"64 256 512 1024 2048"); uint32_t z; while (in>>z) sizes.push_back(z); }
  std::printf("tokens   old, new, old, new in us a layer (speed against the first)\n");
  for (const uint32_t T:sizes) {
    std::vector<uint32_t> cnt(N*L),st(N*L),order(size_t(N)*T*L,0);
    uint32_t top=0,used=0,most=0;
    for (uint32_t l=0;l<L;++l) {
      const auto& counts=real[(l*7+3)%real.size()];
      uint32_t left=T*8;
      for (uint32_t e=0;e<N;++e) { auto& n=cnt[l*N+e]; n=std::min({uint32_t(double(counts[e])*T/528+(rng()%1000)/1000.0),T,left}); left-=n; }
      for (uint32_t e=0;left;e=(e+1)%N) if (counts[e] && cnt[l*N+e]<T) { ++cnt[l*N+e]; --left; }
      if (getenv("EVEN")) std::fill_n(cnt.begin()+l*N,N,T*8/N);   // every expert the same count
      // Every (token, slot) pair goes to one expert; each expert's list is in token order, as moe_group writes it.
      std::vector<uint32_t> pairs(T*8);
      for (uint32_t i=0;i<pairs.size();++i) pairs[i]=i;
      std::ranges::shuffle(pairs,rng);
      uint32_t at=0,next=0;
      for (uint32_t e=0;e<N;++e) {
        const uint32_t n=cnt[l*N+e];
        std::ranges::sort(pairs.begin()+next,pairs.begin()+next+n);
        std::copy_n(pairs.begin()+next,n,order.begin()+(size_t(l)*N+e)*T);
        next+=n; st[l*N+e]=at; at+=(n+7)/8*8; used+=n!=0; most=std::max(most,n);
      }
      top=std::max(top,at);
    }
    if (getenv("EMPTY")) std::ranges::fill(cnt,0u);
    const uint32_t gx=getenv("GX")?atoi(getenv("GX")):(T+63)/64;
    auto cb=put(cnt), sb=put(st), ob=put(order);
    auto x=noise(size_t(T)*(hidden*2+256)), y=noise(size_t(top)*width*2+4096);
    std::vector<ZeBatch> batches;
    for (auto& q:k) {
      // WIDE=1: the second folder's kernel takes groups of 64 output channels (eight threads), not 32.
      const uint32_t lanes=getenv("WIDE") && batches.size()%2 ? 64 : 32;
      batches.push_back(test_value(ZeBatch::create(c,L)));
      for (uint32_t l=0;l<L;++l)
        test_ok(batches.back().add("k",q.kernel,{gx,width/lanes,N},{lanes,1,1},{x,ZeArg(g,l*wb),ZeArg(cb,l*N*4),ZeArg(w,l*wb),ZeArg(sb,l*N*4),y,
            ZeArg::u32(hidden),ZeArg::u32(width),ZeArg::u32(T),ZeArg(ob,size_t(l)*N*T*4)},true));
      test_ok(batches.back().prepare());
    }
    std::vector<uint32_t> first,got(y.size()/4),poison(got.size(),0x4712abcd);
    size_t wrong=0,written=0;
    for (int r=0;r<2;++r) for (size_t q=0;q<4;++q) {
      test_ok(c.copy(y.data<char>(),poison.data(),y.size())); test_ok(batches[q].run(true)); test_ok(c.copy(got.data(),y.data<char>(),y.size()));
      if (first.empty()) { first=got; for (const auto v:got) written+=v!=0x4712abcd; }
      else for (size_t i=0;i<got.size();++i) wrong+=got[i]!=first[i];
    }
    std::vector<std::vector<double>> times(4);
    for (int r=0;r<rounds+2;++r) for (size_t q=0;q<4;++q) {
      const size_t j=(q+r)%4; test_ok(batches[j].run(true));
      if (r>=2) times[j].push_back(test_value(batches[j].timings()).total_ms*1000/L);
    }
    std::printf("%6u ",T);
    double base=0;
    for (auto& v:times) {
      std::ranges::nth_element(v,v.begin()+v.size()/2); const double t=v[v.size()/2]; if (base==0) base=t;
      std::printf(" %9.2f (%.3f)",t,base/t);
    }
    std::printf("  %u experts a layer, at most %u entries; %zu written, %zu wrong\n",used/L,most,written,wrong);
    std::fflush(stdout);
  }
}

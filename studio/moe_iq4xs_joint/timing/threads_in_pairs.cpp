// threads_in_pairs ROUNDS KERNEL OLD_DIR NEW_DIR, run from the repository root: GPU time a call at the engine shapes, and a bit compare (C rounds). SWEEP=channels sweeps the rows of a Q8_0 kernel.
#include "runner/kernel.hpp"
#include "runner/test_support.hpp"
#include "ze/arena.hpp"
#include "ze/batch.hpp"
#include <algorithm>
#include <cstdio>
#include <cstring>
#include <fstream>
#include <functional>
#include <sstream>
#include <string>
using namespace zero;
int main(int argc,char** argv) {
  test_require(argc==5,"eut ROUNDS KERNEL OLD NEW"); auto context=test_value(ZeContext::create()); auto& c=*context;
  const int R=atoi(argv[1]); const std::string K=argv[2]; const auto u=[](uint32_t v){return ZeArg::u32(v);}; std::mt19937 rng(5);
  std::vector<Qwen4ZeKernel> k; for (int i:{3,4,3,4}) k.push_back(test_value(Qwen4ZeKernel::load(c,argv[i],K.c_str())));
  auto arena=test_value(ZeArena::create(c));
  std::vector<uint32_t> junk(4u<<20); for (auto& v:junk) v=rng()&0xafffafffu;   // finite as FP16 and FP32
  const auto noise=[&](size_t bytes) { bytes=(bytes+63)/64*64; auto b=test_value(arena.take(bytes)); for (size_t at=0;at<bytes;at+=junk.size()*4-64*17) test_ok(c.copy(b.data<char>()+at,junk.data(),std::min(junk.size()*4,bytes-at))); return b; };
  const auto put=[&](const std::vector<uint32_t>& v) { auto b=test_value(arena.take(std::max<size_t>(64,v.size()*4))); test_ok(c.copy(b.data<char>(),v.data(),v.size()*4)); return b; };
  std::printf("%s (us a call: old, new, old, new)\n",K.c_str());
  // record(batch, kernel, layer) adds one call
  const auto time=[&](const std::string& label,uint32_t L,ZeBuffer& y,const std::function<Status(ZeBatch&,const ZeKernel&,uint32_t)>& record) {
    std::vector<ZeBatch> b; for (auto& q:k) { b.push_back(test_value(ZeBatch::create(c,L))); for (uint32_t l=0;l<L;++l) test_ok(record(b.back(),q.kernel,l)); test_ok(b.back().prepare()); }
    std::vector<uint32_t> ref,got(y.size()/4),z(got.size(),0x4712abcd); size_t bad=0,nan=0,touched=0,shown=0; size_t by[4]{}; const int checks=getenv("C")?atoi(getenv("C")):3;
    for (int r=0;r<checks;++r) for (size_t q=0;q<4;++q) { test_ok(c.copy(y.data<char>(),z.data(),y.size())); test_ok(b[q].run(true)); test_ok(c.copy(got.data(),y.data<char>(),y.size())); if (ref.empty()) { ref=got; for (auto v:got) { nan+=(v&0x7f800000)==0x7f800000; touched+=v!=0x4712abcd; } } else for (size_t i=0;i<got.size();++i) if (got[i]!=ref[i]) { ++bad; ++by[q]; if (shown++<16) std::printf("    round %d copy %zu word %zu: %08x, first run %08x\n",r,q,i,got[i],ref[i]); } }
    std::vector<std::vector<double>> ms(4); for (int r=0;r<R+2;++r) for (size_t q=0;q<4;++q) { const size_t j=(q+r)%4; test_ok(b[j].run(true)); if (r>=2) ms[j].push_back(test_value(b[j].timings()).total_ms*1000/L); }
    std::printf("  %-22s",label.c_str()); double t0=0; for (auto& v:ms) { std::ranges::nth_element(v,v.begin()+v.size()/2); const double t=v[v.size()/2]; if (t0==0) t0=t; std::printf(" %9.2f (%.3f)",t,t0/t); } std::printf("  [%zu %zu %zu %zu]",by[0],by[1],by[2],by[3]); std::printf("  %zu wrong, %zu written, %zu inf/nan\n",bad,touched,nan); std::fflush(stdout);
  };
  constexpr uint32_t N=256;
  if (K=="moe_iq4xs_joint" || K=="moe_iq4xs_a16") {
    const bool a16=K=="moe_iq4xs_a16"; const uint32_t L=2; const size_t wb=size_t(N)*512*8*136;
    std::vector<std::vector<uint32_t>> lists; { std::ifstream f("studio/moe_q4k_f16/timing/routes.txt"); std::string line; while (std::getline(f,line)) { std::istringstream i(line); std::vector<uint32_t> v; uint32_t z; while (i>>z) v.push_back(z); if (v.size()==N) lists.push_back(v); } }
    test_require(!lists.empty(),"routes");
    auto g=noise(wb*L), w=noise(wb*L);
    for (uint32_t T:a16?std::vector<uint32_t>{64,512,1024}:std::vector<uint32_t>{64,256,512,1024,2048}) {
      std::vector<uint32_t> cnt(N*L),st(N*L); uint32_t top=0;
      for (uint32_t l=0;l<L;++l) { const auto& real=lists[(l*7+3)%lists.size()]; uint32_t left=T*8; for (uint32_t e=0;e<N;++e) { auto& n=cnt[l*N+e]; n=std::min({uint32_t(double(real[e])*T/528+(rng()%1000)/1000.0),T,left}); left-=n; }
        for (uint32_t e=0;left;e=(e+1)%N) if (real[e]&&cnt[l*N+e]<T) { ++cnt[l*N+e]; --left; } uint32_t at=0; for (uint32_t e=0;e<N;++e) { st[l*N+e]=at; at+=(cnt[l*N+e]+7)/8*8; } top=std::max(top,at); }
      auto cb=put(cnt), sb=put(st); auto x=noise(size_t(top)*(a16?4352:4096)), y=noise(size_t(top)*1024+4096);
      const uint32_t entries=a16?32:64, rows=a16?64:32;
      time(std::to_string(T)+" tokens",L,y,[&](ZeBatch& b,const ZeKernel& q,uint32_t l){ return b.add("k",q,{(T+entries-1)/entries,512/rows,N},{rows,1,1},{x,ZeArg(g,l*wb),ZeArg(cb,l*N*4),ZeArg(w,l*wb),ZeArg(sb,l*N*4),y,u(2048),u(512),u(T)},true); });
    }
  } else if (K=="moe_iq4xs_row" || K=="moe_q4k_row" || K=="moe_iq4xs_verify") {
    const uint32_t L=30; const size_t wb=size_t(N)*512*8*136, qb=size_t(N)*2048*2*144; const bool q4=K=="moe_q4k_row", ver=K=="moe_iq4xs_verify";
    auto g=noise(q4?qb:wb), w=noise(q4?64:wb); auto x=noise(4<<20), y=noise(4<<20);
    const auto routes=[&](uint32_t T) { std::vector<uint32_t> r(L*T*16,0),pool(N); for (uint32_t e=0;e<N;++e) pool[e]=e; for (uint32_t i=0;i<L*T;++i) { std::ranges::shuffle(pool,rng); std::copy_n(pool.begin(),8,r.begin()+i*16); } return r; };
    if (!ver) { auto r=put(routes(1)); time("1 token",L,y,[&](ZeBatch& b,const ZeKernel& q,uint32_t l){ return q4?b.add("k",q,{64,1,8},{32,1,1},{x,g,ZeArg(r,l*64),y},true):b.add("k",q,{1,16,8},{64,1,1},{x,g,ZeArg(r,l*64),w,y},true); }); }
    else for (uint32_t T:{2u,3u,4u,8u}) { const auto v=routes(T); std::vector<uint32_t> st(L*N),ord(L*N*8); for (uint32_t l=0;l<L;++l) { std::vector<std::vector<uint32_t>> e(N); for (uint32_t t=0;t<T;++t) for (uint32_t s=0;s<8;++s) e[v[(l*T+t)*16+s]].push_back(t*8+s); uint32_t at=0; for (uint32_t i=0;i<N;++i) { st[l*N+i]=at; at+=uint32_t(e[i].size()+7)/8*8; std::copy(e[i].begin(),e[i].end(),ord.begin()+(l*N+i)*8); } }
      auto r=put(v), s=put(st), o=put(ord); time(std::to_string(T)+" tokens",L,y,[&](ZeBatch& b,const ZeKernel& q,uint32_t l){ return b.add("k",q,{1,16,T*8},{32,1,1},{x,g,ZeArg(r,size_t(l)*T*64),w,ZeArg(s,l*N*4),y,u(2048),u(512),u(8),ZeArg(o,size_t(l)*N*32)},true); }); }
  } else if (K=="gdn_rates") {
    const uint32_t L=30; auto w=noise(L*131072), s=noise(L*8192), x=noise(1024*4096), z=noise(1024*4096), y=noise(1<<20), a=noise(1<<20);
    for (uint32_t T:{8u,64u,256u,512u,1024u}) time(std::to_string(T)+" tokens",L,y,[&](ZeBatch& b,const ZeKernel& q,uint32_t l){ return b.add("k",q,{4,T/8,1},{64,1,1},{x,z,ZeArg(w,l*131072),ZeArg(s,l*8192),y,a},true); });
  } else if (K.starts_with("dense_q5k")) {
    const uint32_t L=30, n=12288; const size_t wb=size_t(n)*1408; auto w=noise(L*wb), x=noise(65536), z=noise(65536), y=noise(1<<20);
    if (K=="dense_q5k_row") time("1 token",L,y,[&](ZeBatch& b,const ZeKernel& q,uint32_t l){ return b.add("k",q,{n/32,1,1},{32,1,1},{x,z,ZeArg(w,l*wb),y},true); });
    else for (uint32_t T:{2u,3u,4u,8u}) time(std::to_string(T)+" tokens",L,y,[&](ZeBatch& b,const ZeKernel& q,uint32_t l){ return b.add("k",q,{n/32,1,1},{32,1,1},{x,z,ZeArg(w,l*wb),y,u(n),u(T)},true); });
  } else if (getenv("SWEEP")) {
    const uint32_t gs=getenv("GS")?atoi(getenv("GS")):32, kk=atoi(getenv("SWEEP")), T=getenv("TOK")?atoi(getenv("TOK")):8;
    for (uint32_t n:{512u,2048u,8192u}) { const size_t wb=size_t(kk)*n, sb=wb/16; const uint32_t L=uint32_t(std::clamp<size_t>((200u<<20)/wb,4,60)); auto w=noise(L*wb), h=noise(L*sb), x=noise(size_t(8)*kk/32*68), y=noise(size_t(8)*n*4+4096), st=put({0,T,0,0});
      char lab[64]; std::snprintf(lab,64,"%ux%u, %u threads",kk,n,n/8);
      time(lab,L,y,[&](ZeBatch& b,const ZeKernel& q,uint32_t l){ return b.add("k",q,{n/gs,1,1},{gs,1,1},{x,ZeArg(w,l*wb),ZeArg(h,l*sb),y,st,u(T),u(kk),u(n)},true); }); }
  } else if (K.starts_with("q8_xmx")) {
    struct S{uint32_t k,n;}; for (S s:{S{4096,2048},S{2048,8192},S{2048,512},S{512,2048}}) {
      const size_t wb=size_t(s.k)*s.n, sb=wb/16; const uint32_t L=uint32_t(std::clamp<size_t>((200u<<20)/wb,4,40)); auto w=noise(L*wb), h=noise(L*sb);
      for (uint32_t T:K=="q8_xmx_a16"?std::vector<uint32_t>{64,256,512,1024}:K=="q8_xmx_row"?std::vector<uint32_t>{1}:std::vector<uint32_t>{getenv("TT")?uint32_t(atoi(getenv("TT"))):8u}) { const uint32_t m=(T+7)/8*8; auto x=noise(size_t(m)*s.k/32*68), y=noise(size_t(m)*s.n*4+4096); auto st=put({0,T,0,0});
        const std::array<uint32_t,3> G=K=="q8_xmx_a16"?std::array<uint32_t,3>{(m+15)/16,(s.n+511)/512,1}:K=="q8_xmx_row"&&!(s.k==512&&s.n==2048)?std::array<uint32_t,3>{s.n/4,1,1}:std::array<uint32_t,3>{s.n/32,1,1}; const uint32_t g=K=="q8_xmx_a16"?128:32;
        time(std::to_string(s.k)+"x"+std::to_string(s.n)+", "+std::to_string(T),L,y,[&](ZeBatch& b,const ZeKernel& q,uint32_t l){ return b.add("k",q,G,{g,1,1},{x,ZeArg(w,l*wb),ZeArg(h,l*sb),y,st,u(K=="q8_xmx_verify"?T:m),u(s.k),u(s.n)},true); }); } }
  } else if (K=="vision_expert_rank") {
    std::vector<uint32_t> cnt(N),ord(size_t(N)*1024); for (auto& v:cnt) v=rng()%3?rng()%64:0; for (auto& v:ord) v=rng()%8192; auto a=put(cnt), o=put(ord), y=noise(4096);
    time("256 experts",30,y,[&](ZeBatch& b,const ZeKernel& q,uint32_t){ return b.add("k",q,{N,1,1},{8,1,1},{a,o,y,u(1024),u(3)},true); });
  }
}

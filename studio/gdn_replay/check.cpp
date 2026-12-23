// gdn_replay against the chain it would replace, gdn_accept then a deferred gdn: every state, y and delta bit for bit,
// then the GPU time of 30 layers of each. Not part of the build; README.md has the command.
// Usage: check KERNEL_DIR   (a folder with gdn.bin, gdn_accept.bin and gdn_replay.bin)
#include "runner/kernel.hpp"
#include "runner/test_support.hpp"
#include "ze/batch.hpp"
#include <algorithm>
#include <cmath>
#include <cstdio>
#include <cstring>
using namespace zero;
int main(int argc,char** argv) {
  test_require(argc==2,"usage: check KERNEL_DIR");
  auto cx=test_value(ZeContext::create()); auto& c=*cx;
  const auto G=test_value(Qwen4ZeKernel::load(c,argv[1],"gdn")),A=test_value(Qwen4ZeKernel::load(c,argv[1],"gdn_accept")),R=test_value(Qwen4ZeKernel::load(c,argv[1],"gdn_replay"));
  const auto i=R.kernel.info(); printf("replay: simd %u grf %u spill %zu\n",(unsigned)i.subgroup_size,(unsigned)i.registers,(size_t)i.spill_bytes);
  constexpr uint32_t H=32,K=16,W=128,rows=H*W; const auto u=[](uint32_t v){return ZeArg::u32(v);};
  std::mt19937 rng(7); const auto up=[&](const auto& d){return qwen4_test_upload(c,d);};
  const auto dt=up(std::vector<float>(H,.5f)); auto rt=qwen4_test_noise(rng,H,1.f); for(auto&v:rt)v=-std::abs(v)-.01f; rt[2]=rt[3]=-237.f; const auto a=up(rt);
  const auto x1=up(qwen4_test_noise(rng,8*(H+2*K)*W,.12f)),x2=up(qwen4_test_noise(rng,8*(H+2*K)*W,.12f));
  auto l1=qwen4_test_noise(rng,8*H,2.f),l2=qwen4_test_noise(rng,8*H,2.f); l1[0]=20.5f;l1[1]=19.5f;l1[2]=-20.5f;l1[3]=-200.5f;l2[0]=20.5f;l2[2]=-40.5f;
  const auto al1=up(l1),al2=up(l2),b1=up(qwen4_test_noise(rng,8*H,2.f)),b2=up(qwen4_test_noise(rng,8*H,2.f));
  auto init=qwen4_test_noise(rng,rows*W,.1f); init.resize(init.size()+W,-777.f); const std::vector<float> fill(9*rows,-778.f);
  int bad=0,n=0;
  const uint32_t full=8; const auto s8=up(std::vector<uint32_t>{31,full,0,0});
  auto st0=up(init),y0=up(fill),d1=up(fill);
  { auto b=test_value(ZeBatch::create(c,1)); test_ok(b.add("g",G.kernel,{2,H,1},{128,1,1},{x1,dt,a,y0,st0,al1,b1,d1,s8,u(H),u(K),u(2)})); test_ok(b.prepare()); test_ok(b.run()); }
  for(uint32_t flags:{2u,0u}) for(uint32_t k=0;k<=8;++k) for(uint32_t m:{0u,1u,2u,3u,4u,8u}) {
    const auto pend=up(std::vector<uint32_t>{31,k,0,0}),step=up(std::vector<uint32_t>{39,m,0,0});
    auto sa=up(init),sb=up(init),ya=up(fill),yb=up(fill),da=up(fill),db=up(fill);
    auto b=test_value(ZeBatch::create(c,3));
    test_ok(b.add("a",A.kernel,{8,H,1},{128,1,1},{x1,dt,a,sa,al1,d1,pend,u(H),u(K)}));
    test_ok(b.add("g",G.kernel,{2,H,1},{128,1,1},{x2,dt,a,ya,sa,al2,b2,da,step,u(H),u(K),u(flags)}));
    test_ok(b.add("r",R.kernel,{2,H,1},{128,1,1},{x2,dt,a,yb,sb,al2,b2,db,step,u(H),u(K),u(flags),x1,al1,d1,pend}));
    test_ok(b.prepare()); for(int q=0;q<2;++q){ if(q){std::memcpy(sa.data<float>(),init.data(),init.size()*4);std::memcpy(sb.data<float>(),init.data(),init.size()*4);} test_ok(b.run());
    const auto cmp=[&](const char*w,const ZeBuffer&p,const ZeBuffer&r){++n;if(std::memcmp(p.data<char>(),r.data<char>(),p.size())){++bad;printf("DIFF %s flags %u pending %u new %u\n",w,flags,k,m);}};
    cmp("state",sa,sb);cmp("y",ya,yb);cmp("deltas",da,db);
    if(k&&!std::memcmp(sa.data<char>(),init.data(),init.size()*4)){++bad;printf("state did not move\n");} }
  }
  printf("bits: %d compared, %d differ\n",n,bad); if(bad) return 1;
  // Timing: 30 layers, device buffers, as the engine: a batch of accepts, then a batch of gdns.
  constexpr int L=30; struct Lay{ZeBuffer s,x1,x2,a1,a2,b,d1,d2,y;}; std::vector<Lay> la;
  const auto dev=[&](size_t f){return test_value(ZeBuffer::create(c,f*4,ZeMemory::device));};
  for(int l=0;l<L;++l){Lay q{dev(rows*W),dev(8*64*W),dev(8*64*W),dev(8*H),dev(8*H),dev(8*H),dev(8*rows),dev(8*rows),dev(8*rows)};
    test_ok(c.copy(q.s.data<char>(),init.data(),size_t(rows)*W*4)); test_ok(c.copy(q.x1.data<char>(),x1.data<char>(),8*64*W*4)); test_ok(c.copy(q.x2.data<char>(),x2.data<char>(),8*64*W*4));
    test_ok(c.copy(q.a1.data<char>(),l1.data(),8*H*4)); test_ok(c.copy(q.a2.data<char>(),l2.data(),8*H*4)); test_ok(c.copy(q.b.data<char>(),b2.data<char>(),8*H*4)); test_ok(c.copy(q.d1.data<char>(),d1.data<char>(),8*rows*4)); la.push_back(std::move(q));}
  for(auto [m,k]:{std::pair{2u,1u},{2u,2u},{4u,2u},{4u,4u},{8u,3u},{8u,8u}}){
    const auto pend=up(std::vector<uint32_t>{31,k,0,0}),step=up(std::vector<uint32_t>{39,m,0,0});
    auto ba=test_value(ZeBatch::create(c,L)),bg=test_value(ZeBatch::create(c,L)),br=test_value(ZeBatch::create(c,L));
    for(int l=0;l<L;++l){auto&q=la[l];
      test_ok(ba.add("a",A.kernel,{8,H,1},{128,1,1},{q.x1,dt,a,q.s,q.a1,q.d1,pend,u(H),u(K)},l==L-1));
      test_ok(bg.add("g",G.kernel,{2,H,1},{128,1,1},{q.x2,dt,a,q.y,q.s,q.a2,q.b,q.d2,step,u(H),u(K),u(2)}));
      test_ok(br.add("r",R.kernel,{2,H,1},{128,1,1},{q.x2,dt,a,q.y,q.s,q.a2,q.b,q.d2,step,u(H),u(K),u(2),q.x1,q.a1,q.d1,pend}));}
    test_ok(ba.prepare());test_ok(bg.prepare());test_ok(br.prepare());
    std::vector<double> t[3]; ZeBatch* bs[3]={&ba,&bg,&br};
    for(int r=0;r<150;++r) for(int j=0;j<3;++j){test_ok(bs[j]->run(true)); t[j].push_back(test_value(bs[j]->timings()).total_ms);}
    double md[3]; for(int j=0;j<3;++j){std::sort(t[j].begin(),t[j].end());md[j]=t[j][75];}
    printf("new %u pending %u: 30 layers: accept %.2f + gdn %.2f = %.2f ms, merged %.2f ms, saves %.2f ms\n",m,k,md[0],md[1],md[0]+md[1],md[2],md[0]+md[1]-md[2]);
  }
}

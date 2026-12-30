// hc_down_prefill then hc_up_mix_gdn: the kernels of 46f12c2c, a token a row, against tiles of eight tokens.
// chain TOKENS ROUNDS OLD_DOWN.bin NEW_DOWN.bin OLD_UP.bin NEW_UP.bin
#include "runner/kernel.hpp"
#include "runner/test_support.hpp"
#include "ze/batch.hpp"
#include <algorithm>
#include <cstdio>
#include <cstring>
using namespace zero;
int main(int argc,char** argv){auto ctx=test_value(ZeContext::create());auto& c=*ctx;const uint32_t m=atoi(argv[1]);std::mt19937 rng(m);
 auto up=[&](size_t n,float s){auto v=qwen4_test_noise(rng,n,s);auto b=test_value(ZeBuffer::create(c,n*4,ZeMemory::device));test_ok(c.copy(b.data<char>(),v.data(),n*4));return b;};
 auto bits=[&](size_t n,bool hf){std::vector<uint32_t> v(n);for(auto&q:v)q=hf?((0x1000+rng()%0x1800)<<16|(0x1000+rng()%0x1800)):rng();auto b=test_value(ZeBuffer::create(c,n*4,ZeMemory::device));test_ok(c.copy(b.data<char>(),v.data(),n*4));return b;};
 auto zero=[&](size_t n){std::vector<uint32_t> v(n,0);auto b=test_value(ZeBuffer::create(c,n*4,ZeMemory::device));test_ok(c.copy(b.data<char>(),v.data(),n*4));return b;};
 const auto packed=up(m*8192ull,1.f),norms=up(m*4,1.f),words=bits(264*2048,false),scales=bits(264*256,true),q6=bits(8192*53,true),residual=up(m*8192ull,2.f),w=up(8192,1.f);
 struct S{ZeModule dm,um;ZeKernel d,u;ZeBuffer low,tiles,hi,lo;ZeBatch both,only_d,only_u;std::vector<double> t[3];};std::vector<S> all;
 const char* D[2]={argv[3],argv[4]};const char* U[2]={argv[5],argv[6]};
 for(int i=0;i<2;++i){auto dm=test_value(ZeModule::load(c,D[i])),um=test_value(ZeModule::load(c,U[i]));auto d=test_value(dm.kernel("hc_down_prefill")),u=test_value(um.kernel(i?"hc_up_mix_gdn":"hc_up_mix_pack16"));
  auto low=zero(m*260),tiles=zero(m*256),hi=zero(m*1024),lo=zero(m*1024);
  auto mk=[&](bool a,bool b){auto t=test_value(ZeBatch::create(c,2));if(a&&i)test_ok(t.add("d",d,{33,(m+31)/32,1},{128,1,1},{packed,norms,words,scales,low,ZeArg::u32(m),tiles,ZeArg::u32(1)}));
   if(a&&!i)test_ok(t.add("d",d,{33,(m+31)/32,1},{128,1,1},{packed,norms,words,scales,low,ZeArg::u32(m)}));
   if(b)test_ok(t.add("u",u,{m/32,32,1},{64,1,1},{i?tiles:low,q6,residual,w,norms,hi,lo,ZeArg::u32(m),ZeArg::u32(2048),ZeArg::u32(i?256:260)}));test_ok(t.prepare());return t;};
  auto a=mk(1,1),b=mk(1,0),e=mk(0,1);all.push_back({std::move(dm),std::move(um),std::move(d),std::move(u),std::move(low),std::move(tiles),std::move(hi),std::move(lo),std::move(a),std::move(b),std::move(e),{}});}
 for(int r=0;r<atoi(argv[2]);++r)for(int k=0;k<3;++k)for(int j=0;j<2;++j){auto& s=all[(j+r)%2];auto& t=k==0?s.both:k==1?s.only_d:s.only_u;test_ok(t.run(true));s.t[k].push_back(test_value(t.timings()).total_ms*1e3);}
 auto rd=[&](const ZeBuffer& b){std::vector<uint32_t> v(b.size()/4);test_ok(c.copy(v.data(),b.data<char>(),b.size()));return v;};
 auto l0=rd(all[0].low),l1=rd(all[1].low),lt=rd(all[1].tiles);size_t bad=0;for(uint32_t t=0;t<m;++t)for(uint32_t r=0;r<260;++r)bad+=l0[t*260+r]!=(r<256?lt[t/8*2048+r*8+t%8]:l1[t*260+r]);
 const bool same=rd(all[0].hi)==rd(all[1].hi)&&rd(all[0].lo)==rd(all[1].lo);
 auto med=[&](int i,int k){auto& v=all[i].t[k];std::ranges::sort(v);return v[v.size()/2];};
 printf("m=%-5u low %s, planes %s | both %.0f -> %.0f us (%.3fx) | down %.0f -> %.0f | up %.0f -> %.0f\n",m,bad?"DIFFERS":"same",same?"same":"DIFFER",med(0,0),med(1,0),med(0,0)/med(1,0),med(0,1),med(1,1),med(0,2),med(1,2));}

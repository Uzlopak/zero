// Compares hc_pack (variant pack-always) + hc_down_prefill as shipped with the pair that keeps no packed copy (no-packed-store,
// residual-input). Assemble all three (`ocloc asm -file KERNEL.bin -dump DIR -device arl-h`) to build/hp/bin/pack-always.bin,
// no-packed-store.bin and residual-input.bin.
// check TOKENS ROUNDS COMBINE [old|new]; time old and new in separate processes, taking turns disturbs the times.
#include "runner/kernel.hpp"
#include "runner/test_support.hpp"
#include "ze/batch.hpp"
#include <algorithm>
#include <cstdio>
#include <cstring>
#include <map>
using namespace zero;
int main(int argc,char** argv){auto ctx=test_value(ZeContext::create());auto& c=*ctx;const uint32_t m=atoi(argv[1]),rounds=atoi(argv[2]),comb=atoi(argv[3]);const std::string only=argc>4?argv[4]:"";std::mt19937 rng(3+m);constexpr size_t H=2048;
 auto raw=[&](size_t n){return test_value(ZeBuffer::create(c,n*4,ZeMemory::device));};auto put=[&](const ZeBuffer& b,const std::vector<float>& v){test_ok(c.copy(b.data<char>(),v.data(),v.size()*4));};
 auto up=[&](size_t n,float s=1.f){auto v=qwen4_test_noise(rng,n,s);auto b=raw(n);put(b,v);return b;};
 const auto vx=qwen4_test_noise(rng,m*4*H,1.f),vl=qwen4_test_noise(rng,size_t(m)*260,1.f);const auto x=raw(vx.size()),low=raw(vl.size());
 const auto w=up(4*H),packed=raw(m*4*H),norms=raw(m*4),block=up(m*H,1e-3f),words=up(264*2*H);std::vector<uint16_t> hv(264*512);for(auto& h:hv)h=uint16_t(0x1000+rng()%0x1800);const auto scales=raw(264*256);test_ok(c.copy(scales.data<char>(),hv.data(),hv.size()*2));
 auto load=[&](const char* f,const char* k){auto mo=test_value(ZeModule::load(c,f));auto ke=test_value(mo.kernel(k));return std::pair(std::move(mo),std::move(ke));};
 const auto p0=load("build/hp/bin/pack-always.bin","hc_pack"),d0=load("build/ze/hc_down_prefill.bin","hc_down_prefill"),p1=load("build/hp/bin/no-packed-store.bin","hc_pack"),d1=load("build/hp/bin/residual-input.bin","hc_down_prefill");
 auto u=[](uint32_t v){return ZeArg::u32(v);};std::array<ZeBatch,2> b{test_value(ZeBatch::create(c,2)),test_value(ZeBatch::create(c,2))};
 for(int i=0;i<2;++i)test_ok(b[i].add("pack",(i?p1:p0).second,{m*4,1,1},{128,1,1},{x,w,packed,norms,block,low,ZeArg::f32(1e-6f),u(comb)}));
 test_ok(b[0].add("down",d0.second,{33,(m+31)/32,1},{128,1,1},{packed,norms,words,scales,low,u(m),low,u(0)}));test_ok(b[1].add("down",d1.second,{33,(m+31)/32,1},{128,1,1},{x,norms,words,scales,low,u(m),w}));
 for(auto& q:b)test_ok(q.prepare());std::vector<char> o[2];int bad=0;
 for(int r=0;r<5;++r)for(int i=0;i<2;++i){put(x,vx);put(low,vl);test_ok(b[i].run());auto& v=o[i];v.resize((vx.size()+vl.size()+m*4)*4);test_ok(c.copy(v.data(),x.data<char>(),vx.size()*4));test_ok(c.copy(v.data()+vx.size()*4,low.data<char>(),vl.size()*4));test_ok(c.copy(v.data()+(vx.size()+vl.size())*4,norms.data<char>(),m*16));if(i)bad+=o[0]!=o[1];}
 std::map<int,std::vector<double>> t[2];for(uint32_t r=0;r<rounds;++r)for(int j=0;j<2;++j){const int i=(j+r)%2;if(only=="old"&&i)continue;if(only=="new"&&!i)continue;put(low,vl);test_ok(b[i].run(true));const auto q=test_value(b[i].timings());t[i][0].push_back(q.total_ms*1e3);t[i][1].push_back(q.dispatch_ms[0]*1e3);t[i][2].push_back(q.dispatch_ms[1]*1e3);}
 for(int i=0;i<2;++i){if(t[i].empty())continue;for(auto&[k,v]:t[i])std::ranges::sort(v);printf("m=%-4u comb=%u %s pair %7.1f pack %7.1f down %7.1f   %d of 5 differ\n",m,comb,i?"new":"old",t[i][0][rounds/4],t[i][1][rounds/4],t[i][2][rounds/4],bad);}}

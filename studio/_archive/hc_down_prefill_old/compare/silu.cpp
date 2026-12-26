// SiLU of hc_down_prefill over many inputs: one live channel, so v = q * 2^k * norm / 4 is known exactly. silu KERNEL.bin DISPATCHES
#include "runner/kernel.hpp"
#include "runner/test_support.hpp"
#include "ze/batch.hpp"
#include <cmath>
#include <cstdio>
#include <cstring>
using namespace zero;
int main(int,char** a){auto ctx=test_value(ZeContext::create());auto& c=*ctx;constexpr uint32_t m=1024;std::mt19937 rng(7);
 auto raw=[&](size_t n){return test_value(ZeBuffer::create(c,n,ZeMemory::device));};auto put=[&](const ZeBuffer& b,const void* p,size_t n){test_ok(c.copy(b.data<char>(),p,n));};
 std::vector<float> p(m*8192,0.f),n(m*4,0.f),y(m*260);for(uint32_t t=0;t<m;++t)p[t*8192]=1.f;
 std::vector<int8_t> w(264*8192,0);std::vector<uint16_t> s(264*256,0x3C00);std::vector<float> k(260);
 for(int r=0;r<260;++r){const int q=64+int(rng()%64);w[size_t(r)*8192]=int8_t(q);const int e=int(rng()%4);s[size_t(r)*256]=uint16_t((15-6-e)<<10);k[r]=float(q)*std::ldexp(1.f,-6-e);}
 const auto bp=raw(p.size()*4),bn=raw(n.size()*4),bw=raw(w.size()),bs=raw(s.size()*2),by=raw(y.size()*4);put(bp,p.data(),p.size()*4);put(bw,w.data(),w.size());put(bs,s.data(),s.size()*2);
 auto mo=test_value(ZeModule::load(c,a[1]));auto ke=test_value(mo.kernel("hc_down_prefill"));auto b=test_value(ZeBatch::create(c,1));test_ok(b.add("d",ke,{33,32,1},{128,1,1},{bp,bn,bw,bs,by,ZeArg::u32(m),by,ZeArg::u32(0)}));test_ok(b.prepare());
 const float edge[]={-1e30f,-110,-105,-104,-100,-88,-87,-60,-30,-10,-1,0,1,10,30,60,88,105,110,1e30f,INFINITY};constexpr int E=20;double rel[E]{},gx[E]{},cx[E]{},ab[E]{};size_t cnt[E]{},sumbad=0,special=0;
 for(int d=0;d<atoi(a[2]);++d){for(uint32_t t=0;t<m;++t){float v;const int mode=rng()%8;const float u=float(rng())/4294967296.f*2-1;if(mode<4)v=u*120;else if(mode<6)v=u*12;else if(mode==6){uint32_t q=rng();memcpy(&v,&q,4);if(!std::isfinite(v)||std::abs(v)>1e37f)v=0.f;}else v=u;n[t*4]=v*4;}
  put(bn,n.data(),n.size()*4);test_ok(b.run());test_ok(c.copy(y.data(),by.data<char>(),y.size()*4));
  for(uint32_t t=0;t<m;++t)for(int r=0;r<260;++r){const float v=std::fma(k[r],n[t*4],0.f)*0.25f,g=y[t*260+r];if(r>=256){sumbad+=memcmp(&g,&v,4)!=0;continue;}
   const float f=v/(1.f+std::exp(-v));const double x=double(v)/(1.0+std::exp(-double(v)));int i=0;while(i<E-1&&!(v<edge[i+1]))++i;++cnt[i];
   if(f==0.f||!std::isfinite(f)){if(memcmp(&f,&g,4)&&!(f==g))++special;if(f==0.f)continue;}
   rel[i]=std::max(rel[i],std::abs(double(g)-f)/std::abs(double(f)));ab[i]=std::max(ab[i],std::abs(double(g)-f));gx[i]=std::max(gx[i],std::abs(g-x)/std::abs(x));cx[i]=std::max(cx[i],std::abs(f-x)/std::abs(x));}}
 printf("gate rows that differ %zu, zero or infinite reference with another result %zu\n   from       to      values  gpu-ref  abs      gpu-exact ref-exact (relative)\n",sumbad,special);for(int i=0;i<E;++i)if(cnt[i])printf("%8.3g %8.3g %11zu  %.1e  %.1e  %.1e  %.1e\n",edge[i],edge[i+1],cnt[i],rel[i],ab[i],gx[i],cx[i]);}

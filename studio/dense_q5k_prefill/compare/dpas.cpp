// Dpas::add16 against the matrix unit on random inputs. tree.cl first: ocloc compile -file tree.cl -device arl-h; then: dpas tree_arl.bin SEED
#include "studio/dpas.hpp"
#include "runner/kernel.hpp"
#include "runner/test_support.hpp"
#include "ze/batch.hpp"
#include <algorithm>
#include <cstdio>
#include <cstring>
#include <stdfloat>
using namespace zero; using F=std::float16_t;
int main(int,char** v){auto ctx=test_value(ZeContext::create());auto& c=*ctx;auto mo=test_value(ZeModule::load(c,v[1]));auto k=test_value(mo.kernel("dp"));
 const uint32_t G=20000,N=G*64;std::mt19937 rng(v[2]?std::atoi(v[2]):3);
 for(int kind=0;kind<4;++kind){std::vector<F> a(N*2),b(N*2);std::vector<float> acc(N),y(N);
  // 0: 5-bit integers as weights, any FP16 activations; 1: activations of similar size; 2: any times any; 3: ones as weights
  for(auto& x:a){uint16_t u=rng()&0x7fff;if(kind==1||kind==3)u=0x3000+rng()%0x1800;if((u&0x7c00)==0x7c00)u&=0x3fff;u|=(rng()&1)<<15;std::memcpy(&x,&u,2);}
  for(auto& x:b){if(kind==3)x=F(1);else if(kind==2){uint16_t u=0x2000+rng()%0x3000;u|=(rng()&1)<<15;std::memcpy(&x,&u,2);}else x=F(float(rng()%32));}
  for(auto& x:acc)x=(float(rng())/4e9f-.5f)*std::ldexp(1.f,int(rng()%24)-(kind==1||kind==3?6:0));
  auto up=[&](const void* p,size_t n){auto z=test_value(ZeBuffer::create(c,n,ZeMemory::device));test_ok(c.copy(z.data<char>(),p,n));return z;};
  auto A=up(a.data(),N*4),B=up(b.data(),N*4),C=up(acc.data(),N*4),Y=up(y.data(),N*4);auto t=test_value(ZeBatch::create(c,1));test_ok(t.add("d",k,{G,1,1},{8,1,1},{A,B,C,Y}));test_ok(t.prepare());test_ok(t.run());test_ok(c.copy(y.data(),Y.data<float>(),N*4));
  size_t bad=0,n=0;for(uint32_t g=0;g<G;++g)for(int tok=0;tok<8;++tok)for(int l=0;l<8;++l){const size_t ix=size_t(g)*64+tok*8+l;float x[16],w[16];for(int j=0;j<16;++j){x[j]=float(a[(size_t(g)*64+tok*8+j/2)*2+j%2]);w[j]=float(b[(size_t(g)*64+j/2*8+l)*2+j%2]);}
    const float r=Dpas::add16(acc[ix],x,w);++n;bad+=r!=y[ix];}
  printf("full instruction, kind %d: %zu of %zu differ\n",kind,bad,n);}}

// How one FP16 dpas groups its additions. tree.cl first: ocloc compile -file tree.cl -device arl-h; then: tree tree_arl.bin
// Which of 17 terms (acc = 16) meet first: +B at i, -B at j, e at k. '1' where e survives.
#include "runner/kernel.hpp"
#include "runner/test_support.hpp"
#include "ze/batch.hpp"
#include <cstdio>
#include <cstring>
#include <stdfloat>
using namespace zero; using F=std::float16_t;
int main(int,char** v){auto ctx=test_value(ZeContext::create());auto& c=*ctx;auto mo=test_value(ZeModule::load(c,v[1]));auto k=test_value(mo.kernel("dp"));
 const uint32_t G=17*17*17,N=G*64;
 for(int gap:{24,25,26,28,32,36,40,48}){std::vector<F> a(N*2,F(0)),b(N*2,F(0));std::vector<float> acc(N,0.f),y(N);const float big=std::ldexp(1.f,20),e=std::ldexp(1.f,20-gap);
  auto put=[&](size_t g,int i,float x){if(i==16){acc[g*64]=x;return;}int q;const float m=std::frexp(x,&q);--q;a[(g*64+i/2)*2+i%2]=F(std::ldexp(m*2,q/2));b[(g*64+i/2*8)*2+i%2]=F(std::ldexp(1.f,q-q/2));};
  for(int i=0;i<17;++i)for(int j=0;j<17;++j)for(int z=0;z<17;++z)if(i!=j&&j!=z&&i!=z){const size_t g=(i*17+j)*17+z;put(g,i,big);put(g,j,-big);put(g,z,e);}
  auto up=[&](const void* p,size_t n){auto z=test_value(ZeBuffer::create(c,n,ZeMemory::device));test_ok(c.copy(z.data<char>(),p,n));return z;};
  auto A=up(a.data(),N*4),B=up(b.data(),N*4),C=up(acc.data(),N*4),Y=up(y.data(),N*4);auto t=test_value(ZeBatch::create(c,1));test_ok(t.add("d",k,{G,1,1},{8,1,1},{A,B,C,Y}));test_ok(t.prepare());test_ok(t.run());test_ok(c.copy(y.data(),Y.data<float>(),N*4));
  size_t alive=0,odd=0,all=0;for(int i=0;i<17;++i)for(int j=0;j<17;++j)for(int z=0;z<17;++z)if(i!=j&&j!=z&&i!=z){const float r=y[((i*17+j)*17+z)*64];++all;alive+=r==e;odd+=r!=e&&r!=0;}
  printf("tiny = big / 2^%d: survives in %zu of %zu, neither kept nor lost %zu\n",gap,alive,all,odd);
  if(gap==26||gap==40)for(int i=0;i<17;++i)for(int j=i+1;j<17;++j){printf("%2d %2d ",i,j);for(int z=0;z<17;++z)putchar(z==i||z==j?'.':y[((i*17+j)*17+z)*64]==e?'1':'0');puts(j%3==0?"":"");}}}

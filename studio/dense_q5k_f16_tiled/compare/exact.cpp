// dense_q5k_f16_tiled and its FP32 reference against the result in double. exact CASE.yaml KERNEL.bin SEEDS
#include "core/file_read.hpp"
#include "runner/kernel.hpp"
#include "runner/test_support.hpp"
#include "studio/fill.hpp"
#include "studio/reference.hpp"
#include "ze/batch.hpp"
#include <cstdio>
#include <cstring>
#include <fstream>
#include <stdfloat>
using namespace zero;
int main(int argc,char** argv){if(argc!=4)return 1;auto ctx=test_value(ZeContext::create());auto& c=*ctx;std::ifstream f(argv[1]);const auto spec=test_value(parse_studio_case(test_value(read_text(f,argv[1]))));
 auto mo=test_value(ZeModule::load(c,argv[2]));auto ke=test_value(mo.kernel("dense_q5k_f16_tiled"));const auto& st=spec.stages.front();const uint32_t m=std::stoul(st.args[4]),k=std::stoul(st.args[5]),n=std::stoul(st.args[6]);
 double top[3]{},rel[3]{};size_t count=0,differ=0;const char* what[3]={"kernel against exact","reference against exact","kernel against reference"};
 for(int seed=1;seed<=atoi(argv[3]);++seed){std::mt19937 rng(seed);StudioBytes in;std::map<std::string,ZeBuffer> b;
  for(const auto& s:spec.buffers){std::vector<char> v(s.bytes,0);if(s.input())studio_fill(s,(uint32_t*)v.data(),s.bytes/4,rng);auto z=test_value(ZeBuffer::create(c,s.bytes,ZeMemory::device));test_ok(c.copy(z.data<char>(),v.data(),s.bytes));if(s.input())in[s.name]=v;b.emplace(s.name,std::move(z));}
  const auto want=test_value(studio_reference(spec,in));auto t=test_value(ZeBatch::create(c,1));const auto u=ZeArg::u32;
  test_ok(t.add("q",ke,{(m+63)/64,(n+255)/256,1},{128,1,1},{b.at("x16"),b.at("x16lo"),b.at("weights"),b.at("y"),u(m),u(k),u(n)}));test_ok(t.prepare());test_ok(t.run());
  std::vector<char> got(want.size());test_ok(c.copy(got.data(),b.at("y").data<char>(),got.size()));
  auto h=[](const char* p){std::float16_t x;std::memcpy(&x,p,2);return double(float(x));};const char *W=in["weights"].data(),*X=in["x16"].data(),*E=in["x16lo"].data();
  for(uint32_t r=0;r<n;r+=7){std::vector<double> w(k);
   for(uint32_t i=0;i<k;++i){const auto* p=(const unsigned char*)W+(size_t(r)*(k/256)+i/256)*176;const unsigned j=i%256/32,v=i%32;const auto* s=p+4;
    const unsigned sc=j<4?s[j]&63:(s[j+4]&15)|(s[j-4]>>6)<<4,mn=j<4?s[j+4]&63:(s[j+4]>>4)|(s[j]>>6)<<4,q=((p[48+j/2*32+v]>>(4*(j&1)))&15)|((p[16+v]>>j)&1)<<4;w[i]=h((const char*)p)*sc*q-h((const char*)p+2)*mn;}
   for(uint32_t tk=0;tk<m;++tk){double sum=0,size=0;for(uint32_t i=0;i<k;++i){const size_t at=size_t(tk/8)*k*16+(size_t(i/32)*128+i%32/16*64+tk%8*8+i%16/2)*4+i%2*2;const double x=h(X+at)+h(E+at);sum+=x*w[i];size+=std::abs(x*w[i]);}
    float g,e;std::memcpy(&g,got.data()+(size_t(tk)*n+r)*4,4);std::memcpy(&e,want.data()+(size_t(tk)*n+r)*4,4);++count;differ+=std::memcmp(&g,&e,4)!=0;const double d[3]={std::abs(g-sum),std::abs(e-sum),std::abs(double(g)-e)};
    for(int q=0;q<3;++q){const double base=q==2?std::abs(double(e)):std::abs(sum);top[q]=std::max(top[q],d[q]/std::max(1.,base));if(size>0)rel[q]=std::max(rel[q],d[q]/size);}}}}
 printf("%zu values, %zu differ from the reference\n",count,differ);for(int q=0;q<3;++q)printf("%-26s studio error %.1e, against the size of the terms added %.1e\n",what[q],top[q],rel[q]);}

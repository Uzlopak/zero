// Where hc_up_mix_pack16 differs from the CPU reference: planes alone, their sum, and the sum against the size of its four terms.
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
int main(int argc,char** argv){auto ctx=test_value(ZeContext::create());auto& c=*ctx;std::ifstream f(argv[1]);const auto spec=test_value(parse_studio_case(test_value(read_text(f,argv[1]))));
 auto mo=test_value(ZeModule::load(c,argv[2]));auto k=test_value(mo.kernel("hc_up_mix_pack16"));const uint32_t m=40;
 double worst_hi=0,worst_lo=0,worst_sum=0,worst_term=0;size_t n=0,hd=0,ld=0,sd=0;
 for(int seed=1;seed<=atoi(argv[3]);++seed){std::mt19937 rng(seed);StudioBytes in;std::map<std::string,ZeBuffer> b;
  for(const auto& s:spec.buffers){std::vector<char> v(s.bytes,0);if(s.input())studio_fill(s,(uint32_t*)v.data(),s.bytes/4,rng);
   // Gates of ordinary size: activations about 0.03 against weights up to 32.
   auto z=test_value(ZeBuffer::create(c,s.bytes,ZeMemory::device));test_ok(c.copy(z.data<char>(),v.data(),s.bytes));if(s.input())in[s.name]=v;b.emplace(s.name,std::move(z));}
  const auto want=test_value(studio_reference(spec,in));auto t=test_value(ZeBatch::create(c,1));auto a=[&](const char* q)->ZeBuffer&{return b.at(q);};
  test_ok(t.add("u",k,{2,32,1},{64,1,1},{a("low"),a("up"),a("residual"),a("norm"),a("norms"),a("x16"),a("x16lo"),ZeArg::u32(m),ZeArg::u32(2048),ZeArg::u32(256)}));test_ok(t.prepare());test_ok(t.run());
  const size_t P=262144;std::vector<char> hi(P),lo(P);test_ok(c.copy(hi.data(),a("x16").data<char>(),P));test_ok(c.copy(lo.data(),a("x16lo").data<char>(),P));
  auto h=[&](const char* p,size_t i){std::float16_t x;std::memcpy(&x,p+2*i,2);return double(float(x));};auto fl=[&](const char* q,size_t i){float x;std::memcpy(&x,in.at(q).data()+4*i,4);return double(x);};
  for(uint32_t tk=0;tk<m;++tk)for(uint32_t ch=0;ch<2048;++ch){const size_t i=(size_t(tk/8)*16*2048+size_t(ch&~15u)*16+size_t(tk%8)*32+(ch&15)*2)/2;
   const double gh=h(hi.data(),i),gl=h(lo.data(),i),wh=h(want.data(),i),wl=h(want.data()+P,i),g=gh+gl,w=wh+wl;double terms=0;for(int s=0;s<4;++s)terms+=std::abs(fl("residual",(size_t(tk)*4+s)*2048+ch)*fl("norms",tk*4+s)*fl("norm",s*2048+ch))/4;
   ++n;hd+=gh!=wh;ld+=gl!=wl;sd+=g!=w;worst_hi=std::max(worst_hi,std::abs(gh-wh)/std::max(1.,std::abs(wh)));worst_lo=std::max(worst_lo,std::abs(gl-wl)/std::max(1.,std::abs(wl)));
   worst_sum=std::max(worst_sum,std::abs(g-w)/std::max(1.,std::abs(w)));if(terms>0)worst_term=std::max(worst_term,std::abs(g-w)/terms);}}
 printf("%zu values: high plane differs %zu (worst %.1e), low plane %zu (%.1e), sum %zu (%.1e); sum against its terms %.1e\n",n,hd,worst_hi,ld,worst_lo,sd,worst_sum,worst_term);}

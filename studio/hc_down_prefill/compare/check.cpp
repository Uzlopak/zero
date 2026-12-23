// Bits of every token and row at any token count, against the first kernel: cmp TOKENS RUNS OLD.bin NEW.bin ... A path with "64-tokens" gets 64-token groups.
#include "runner/kernel.hpp"
#include "runner/test_support.hpp"
#include "ze/batch.hpp"
#include <cstdio>
#include <cstring>
#include <cstring>
using namespace zero;
static uint32_t tile(const char* f){return strstr(f,"64-tokens")?64:32;}
int main(int argc,char** argv){auto ctx=test_value(ZeContext::create());auto& c=*ctx;const uint32_t m=atoi(argv[1]);std::mt19937 rng(m);
 auto up=[&](size_t n){auto v=qwen4_test_noise(rng,n,1.f);auto b=test_value(ZeBuffer::create(c,n*4,ZeMemory::device));test_ok(c.copy(b.data<char>(),v.data(),n*4));return b;};
 auto bits=[&](size_t n,bool hf){std::vector<uint32_t> v(n);for(auto&q:v)q=hf?((0x1000+rng()%0x1800)<<16|(0x1000+rng()%0x1800)):rng();auto b=test_value(ZeBuffer::create(c,n*4,ZeMemory::device));test_ok(c.copy(b.data<char>(),v.data(),n*4));return b;};
 const auto p=up(m*8192),n=up(m*4),w=bits(264*2048,false),s=bits(264*256,true),y=up(m*260+64);std::vector<float> ref(m*260+64),got(ref.size()),fill(ref.size(),7.f);
 for(int i=3;i<argc;++i){auto mo=test_value(ZeModule::load(c,argv[i]));auto k=test_value(mo.kernel("hc_down_prefill"));auto b=test_value(ZeBatch::create(c,1));test_ok(b.add("d",k,{33,(m+tile(argv[i])-1)/tile(argv[i]),1},{128,1,1},{p,n,w,s,y,ZeArg::u32(m),y,ZeArg::u32(0)}));test_ok(b.prepare());
  size_t bad=0;for(int r=0;r<atoi(argv[2]);++r){test_ok(c.copy(y.data<char>(),fill.data(),fill.size()*4));test_ok(b.run());test_ok(c.copy(got.data(),y.data<char>(),got.size()*4));if(i==3&&!r)ref=got;
   for(size_t j=0;j<got.size();++j)if(memcmp(&got[j],&ref[j],4)){if(bad++<6)printf("  token %zu row %zu: %g, was %g\n",j/260,j%260,got[j],ref[j]);}}
  printf("m=%u %s: %zu differ\n",m,argv[i],bad);}}

// What the bit, rounding and math probes should compute, lane by lane from x, y, z and w (eight dwords each in a).
#include "lanes.hpp"
#include <algorithm>
#include <cmath>

namespace zero::opcodes {
namespace {
uint32_t reverse(uint32_t v) {
  uint32_t out=0;
  for (int i=0;i<32;++i) out|=((v>>i)&1u)<<(31-i);
  return out;
}
uint32_t field(uint32_t width, uint32_t offset, uint32_t v, bool sign) {
  width&=31; offset&=31;
  if (!width) return 0;
  if (width+offset>=32) return sign?uint32_t(int32_t(v)>>offset):v>>offset;
  const uint32_t top=v<<(32-width-offset);
  return sign?uint32_t(int32_t(top)>>(32-width)):top>>(32-width);
}
uint32_t mask(uint32_t width, uint32_t offset) { return ((1u<<(width&31))-1)<<(offset&31); }
uint32_t lowest(uint32_t v) { return v?uint32_t(std::countr_zero(v)):0xffffffffu; }
uint32_t highest(uint32_t v) { return v?uint32_t(std::countl_zero(v)):0xffffffffu; }
uint32_t bits_of(float v) { return std::bit_cast<uint32_t>(v); }
float value(uint32_t v) { return std::bit_cast<float>(v); }

// x, y random; z and w field widths and offsets (0..31), as the shifts of rol and ror.
Inputs words(uint32_t seed) {
  Inputs in{random_words(seed,32),std::vector<uint32_t>(32,0)};
  for (size_t i=16;i<32;++i) in.a[i]%=32;
  in.a[0]=0; in.a[1]=0xffffffffu; in.a[2]=1; in.a[3]=0x80000000u;
  return in;
}
}

Family bits_family() {
  return {"bits",1,512,words(11),{
    lane("bfn.F8",0,[](Lane v) { return v.z|(v.x&v.y); }),
    lane("bfn.96",1,[](Lane v) { return v.x^v.y^v.z; }),
    lane("bfn.D8",2,[](Lane v) { return (v.x&v.y)|(~v.x&v.z); }),
    lane("bfe ud",3,[](Lane v) { return field(v.z,v.w,v.x,false); }),
    lane("bfe d",4,[](Lane v) { return field(v.z,v.w,v.x,true); }),
    lane("bfi1",5,[](Lane v) { return mask(v.z,v.w); }),
    lane("bfi2",6,[](Lane v) {
      const uint32_t m=mask(v.z,v.w), shift=m?uint32_t(std::countr_zero(m)):0;
      return ((v.x<<shift)&m)|(v.y&~m); }),
    lane("bfrev",7,[](Lane v) { return reverse(v.x); }),
    lane("cbit",8,[](Lane v) { return uint32_t(std::popcount(v.x)); }),
    lane("fbh ud",9,[](Lane v) { return highest(v.x); }),
    lane("fbh d",10,[](Lane v) { return highest(int32_t(v.x)<0?~v.x:v.x); }),
    lane("fbl",11,[](Lane v) { return lowest(v.x); }),
    lane("lzd",12,[](Lane v) { return uint32_t(std::countl_zero(v.x)); }),
    lane("rol",13,[](Lane v) { return std::rotl(v.x,int(v.w&31)); }),
    lane("ror",14,[](Lane v) { return std::rotr(v.x,int(v.w&31)); })}};
}

// x: halves and fractions of both signs; y: large, small and whole values.
Family rounding_family() {
  Inputs in{std::vector<uint32_t>(32,0),std::vector<uint32_t>(32,0)};
  const float x[8]={-2.5f,-1.5f,-.5f,.5f,1.5f,2.5f,3.75f,-3.75f};
  const float y[8]={1e9f,-.25f,.25f,100.75f,-100.75f,8388607.5f,-7.f,0.f};
  for (int i=0;i<8;++i) { in.a[size_t(i)]=bits_of(x[i]); in.a[size_t(8+i)]=bits_of(y[i]); }
  return {"rounding",1,512,in,{
    lane("rnde x",0,[](Lane v) { return bits_of(std::nearbyint(value(v.x))); }),
    lane("rndu x",1,[](Lane v) { return bits_of(std::ceil(value(v.x))); }),
    lane("rndd x",2,[](Lane v) { return bits_of(std::floor(value(v.x))); }),
    lane("rndz x",3,[](Lane v) { return bits_of(std::trunc(value(v.x))); }),
    lane("frc x",4,[](Lane v) { return bits_of(value(v.x)-std::floor(value(v.x))); }),
    lane("rnde y",5,[](Lane v) { return bits_of(std::nearbyint(value(v.y))); }),
    lane("rndu y",6,[](Lane v) { return bits_of(std::ceil(value(v.y))); }),
    lane("rndd y",7,[](Lane v) { return bits_of(std::floor(value(v.y))); }),
    lane("rndz y",8,[](Lane v) { return bits_of(std::trunc(value(v.y))); }),
    lane("frc y",9,[](Lane v) { return bits_of(value(v.y)-std::floor(value(v.y))); })}};
}

// x positive, y of both signs and not zero, z small whole numbers. exp and log are to base two. The `m` forms give a
// first approximation only; invm(a, b) is one of 1 / a.
Family math_family() {
  Inputs in{std::vector<uint32_t>(32,0),std::vector<uint32_t>(32,0)};
  const float x[8]={.5f,2.f,3.5f,100.f,.001f,7.f,9.f,16.f};
  const float y[8]={-1.5f,2.5f,-3.25f,4.f,.5f,-.5f,3.f,-6.f};
  for (int i=0;i<8;++i) {
    in.a[size_t(i)]=bits_of(x[i]); in.a[size_t(8+i)]=bits_of(y[i]); in.a[size_t(16+i)]=bits_of(float(i+1));
  }
  Family family{"math",1,640,in,{
    lane("exp2(y)",0,[](Lane v) { return bits_of(std::exp2(value(v.y))); },1e-5f),
    lane("log2(x)",1,[](Lane v) { return bits_of(std::log2(value(v.x))); },1e-5f),
    lane("sqt(x)",2,[](Lane v) { return bits_of(std::sqrt(value(v.x))); },1e-6f),
    lane("rsqt(x)",3,[](Lane v) { return bits_of(1.f/std::sqrt(value(v.x))); },1e-5f),
    lane("inv(x)",4,[](Lane v) { return bits_of(1.f/value(v.x)); },1e-6f),
    lane("sin(y)",5,[](Lane v) { return bits_of(std::sin(value(v.y))); },1e-4f),
    lane("cos(y)",6,[](Lane v) { return bits_of(std::cos(value(v.y))); },1e-4f),
    lane("invm(y,1)",7,[](Lane v) { return bits_of(1.f/value(v.y)); },.02f),
    lane("rsqtm(x)",8,[](Lane v) { return bits_of(1.f/std::sqrt(value(v.x))); },.02f),
    lane("madm z+x*invm(y,1)",9,[](Lane v) { return bits_of(value(v.z)+value(v.x)/value(v.y)); },.05f),
    lane("invm(y,x)",10,[](Lane v) { return bits_of(1.f/value(v.y)); },.02f),
    // The XOR of one exp2 at two widths, computed on the GPU: y and z at sixteen lanes, y one lane at a time.
    {"exp2 simd16^simd8",16,16,[](const Inputs&, uint32_t, uint32_t* out) { std::fill(out,out+16,0u); },0},
    lane("exp2 simd1^simd8",18,[](Lane) { return 0u; })}};
  return family;
}
}

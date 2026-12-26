// What the type probes should compute: BF16 and FP16 conversions, and mad with a 16-bit float in each position.
#include "lanes.hpp"
#include <cfloat>
#include <limits>
#include <stdfloat>

namespace zero::opcodes {
namespace {
// Registers of a, by dword.
constexpr uint32_t X=0, Y=8, ROUND=16, EDGE=24, BF=32, HF=40, BF_SPECIAL=48, HF_SPECIAL=56, DENORMAL=64;

float real(const Inputs& in, uint32_t at) { return std::bit_cast<float>(in.a[at]); }
// Half n of the registers from dword `at`.
uint16_t half(const Inputs& in, uint32_t at, uint32_t n) { return uint16_t(in.a[at+n/2]>>(16*(n%2))); }
template<class Half> float widen(uint16_t bits) { return float(std::bit_cast<Half>(bits)); }
template<class Half> uint16_t narrow(float v) { return std::bit_cast<uint16_t>(static_cast<Half>(v)); }

template<class F>
Probe floats(std::string name, uint32_t slot, uint32_t count, F f) {
  return {std::move(name),slot,count,[f,count](const Inputs& in, uint32_t, uint32_t* out) {
    for (uint32_t n=0;n<count;++n) out[n]=std::bit_cast<uint32_t>(float(f(in,n)));
  },0};
}
// `count` packed 16-bit results.
template<class F>
Probe halves(std::string name, uint32_t slot, uint32_t count, F f) {
  return {std::move(name),slot,count/2,[f,count](const Inputs& in, uint32_t, uint32_t* out) {
    for (uint32_t n=0;n<count;n+=2) out[n/2]=uint32_t(f(in,n))|(uint32_t(f(in,n+1))<<16);
  },0};
}

// The conversions of one 16-bit type: eleven slots from `first`. `values` and `special` are its input registers.
template<class Half>
void conversions(std::vector<Probe>& out, const std::string& type, uint32_t first, uint32_t values, uint32_t special) {
  const auto from=[](uint32_t at, uint32_t step, uint32_t start) {
    return [=](const Inputs& in, uint32_t n) { return widen<Half>(half(in,at,start+step*n)); };
  };
  const auto to=[](uint32_t at) {
    return [=](const Inputs& in, uint32_t n) { return narrow<Half>(real(in,at+n)); };
  };
  const std::string wide=type+"->f", packed="f->"+type;
  out.push_back(floats(wide,first,8,from(values,1,0)));
  out.push_back(floats(wide+" hi",first+1,8,from(values,1,8)));
  out.push_back(floats(wide+" 16",first+2,16,from(values,1,0)));
  out.push_back(floats(type+"<2>->f",first+4,8,from(values,2,0)));
  out.push_back(floats(type+" special->f",first+5,8,from(special,1,0)));
  out.push_back(halves(packed,first+6,8,to(ROUND)));
  out.push_back(halves(packed+" edge",first+7,8,to(EDGE)));
  out.push_back(halves(packed+" denorm",first+8,8,to(DENORMAL)));
  out.push_back(halves(packed+" 16",first+9,16,to(X)));
  out.push_back({packed+" <2>",first+10,8,[](const Inputs& in, uint32_t, uint32_t* dwords) {
    for (uint32_t n=0;n<8;++n) dwords[n]=narrow<Half>(real(in,ROUND+n));
  },0});
}

// mad dst src0 src1 src2 is src0 + src1 * src2. One operand is the 16-bit float, from the lower or upper half of its register.
template<class Half>
void mads(std::vector<Probe>& out, const std::string& type, uint32_t first, uint32_t values) {
  const auto h=[values](const Inputs& in, uint32_t n) { return widen<Half>(half(in,values,n)); };
  out.push_back(floats("mad "+type+" src0",first,8,[h](const Inputs& in, uint32_t n) {
    return h(in,n)+real(in,X+n)*real(in,Y+n); }));
  out.push_back(floats("mad "+type+" src1",first+1,8,[h](const Inputs& in, uint32_t n) {
    return real(in,X+n)+h(in,n)*real(in,Y+n); }));
  out.push_back(floats("mad "+type+" src2",first+2,8,[h](const Inputs& in, uint32_t n) {
    return real(in,X+n)+real(in,Y+n)*h(in,n); }));
}

// Small whole numbers, so that every mad is exact; then values that show the rounding and the ends of each range.
Inputs operands() {
  Inputs in{std::vector<uint32_t>(96,0),std::vector<uint32_t>(32,0)};
  const auto put=[&](uint32_t at, const float (&v)[8]) {
    for (uint32_t i=0;i<8;++i) in.a[at+i]=std::bit_cast<uint32_t>(v[i]);
  };
  const auto pack=[&](uint32_t at, const uint16_t (&v)[16]) {
    for (uint32_t i=0;i<16;++i) in.a[at+i/2]|=uint32_t(v[i])<<(16*(i%2));
  };
  const float inf=std::numeric_limits<float>::infinity();
  put(X,{1,-2,3,-4,5,-6,7,-8});
  put(Y,{8,7,-6,5,-4,3,-2,1});
  put(ROUND,{1+0x1p-8f,1+0x3p-8f,1+0x1p-11f,1+0x3p-11f,.1f,-.1f,3.14159274f,-1000.3f});
  put(EDGE,{65504,65520,FLT_MAX,-FLT_MAX,inf,-inf,-0.f,65536});
  put(DENORMAL,{1e-40f,0x1p-133f,0x1p-134f,-1e-40f,0x1p-24f,0x1p-25f,3e-5f,-6e-8f});
  const int bf[16]={2,-3,5,-7,11,-13,17,-19,23,29,-31,37,-41,43,47,-53};
  const int hf[16]={-2,3,-5,9,-11,15,-17,21,-23,27,-29,33,-35,39,-45,51};
  uint16_t packed[16];
  for (int i=0;i<16;++i) packed[i]=narrow<std::bfloat16_t>(float(bf[i]));
  pack(BF,packed);
  for (int i=0;i<16;++i) packed[i]=narrow<std::float16_t>(float(hf[i]));
  pack(HF,packed);
  // inf, -inf, -0, 0, the largest, the smallest normal, denormals, +-1, more of both ends.
  pack(BF_SPECIAL,{0x7f80,0xff80,0x8000,0x0000,0x7f7f,0x0080,0x0001,0x807f,0x3f80,0xbf80,0x0040,0x7f00,0xff7f,0x8080,0x0100,0x4000});
  pack(HF_SPECIAL,{0x7c00,0xfc00,0x8000,0x0000,0x7bff,0x0400,0x0001,0x83ff,0x3c00,0xbc00,0x0200,0x7800,0xfbff,0x8400,0x0800,0x4000});
  return in;
}
}

// Slots 0-10 and 12-22 the conversions, 23-32 mad with bf, 33-36 mad with hf.
Family types_family() {
  std::vector<Probe> probes;
  conversions<std::bfloat16_t>(probes,"bf",0,BF,BF_SPECIAL);
  conversions<std::float16_t>(probes,"hf",12,HF,HF_SPECIAL);
  const auto bf=[](const Inputs& in, uint32_t n) { return widen<std::bfloat16_t>(half(in,BF,n)); };
  const auto x=[](const Inputs& in, uint32_t n) { return real(in,X+n); };
  const auto y=[](const Inputs& in, uint32_t n) { return real(in,Y+n); };
  mads<std::bfloat16_t>(probes,"bf",23,BF);
  probes.push_back(floats("mad bf src2<2>",26,8,[=](const Inputs& in, uint32_t n) { return x(in,n)+y(in,n)*bf(in,2*n); }));
  probes.push_back(floats("mad bf src1 hi",27,8,[=](const Inputs& in, uint32_t n) { return x(in,n)+bf(in,8+n)*y(in,n); }));
  probes.push_back(floats("mad bf src1 src2",28,8,[=](const Inputs& in, uint32_t n) { return x(in,n)+bf(in,n)*bf(in,8+n); }));
  probes.push_back(floats("mad bf all",29,8,[=](const Inputs& in, uint32_t n) { return bf(in,n)+bf(in,8+n)*bf(in,n); }));
  // Sixteen lanes read x and y as one operand.
  probes.push_back(floats("mad bf src1 16",30,16,[=](const Inputs& in, uint32_t n) { return x(in,n)+bf(in,n)*x(in,n); }));
  probes.push_back(halves("mad f->bf",32,8,[=](const Inputs& in, uint32_t n) {
    return narrow<std::bfloat16_t>(x(in,n)+y(in,n)*x(in,n)); }));
  mads<std::float16_t>(probes,"hf",33,HF);
  probes.push_back(halves("mad f->hf",36,8,[=](const Inputs& in, uint32_t n) {
    return narrow<std::float16_t>(x(in,n)+y(in,n)*x(in,n)); }));
  return {"types",1,1280,operands(),std::move(probes)};
}
}

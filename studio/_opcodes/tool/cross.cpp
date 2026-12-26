// Forms the vISA documentation does not list: BF16 beside FP16 or integers. One a kernel; they may hang the GPU.
#include "lanes.hpp"
#include <stdfloat>

namespace zero::opcodes {
namespace {
// Registers of a, by dword: x (f32), integers, 16 bf16, 16 fp16.
constexpr uint32_t X=0, INT=8, BF=16, HF=24;

uint16_t half(const Inputs& in, uint32_t at, uint32_t n) { return uint16_t(in.a[at+n/2]>>(16*(n%2))); }
float bf(const Inputs& in, uint32_t n) { return float(std::bit_cast<std::bfloat16_t>(half(in,BF,n))); }
float hf(const Inputs& in, uint32_t n) { return float(std::bit_cast<std::float16_t>(half(in,HF,n))); }
uint16_t to_bf(float v) { return std::bit_cast<uint16_t>(static_cast<std::bfloat16_t>(v)); }
uint16_t to_hf(float v) { return std::bit_cast<uint16_t>(static_cast<std::float16_t>(v)); }

Inputs operands() {
  Inputs in{std::vector<uint32_t>(32,0),std::vector<uint32_t>(32,0)};
  const float x[8]={1,-2,3,-4,5,-6,7,-8};
  const int ints[8]={7,-8,1000003,-1000003,16777217,255,-256,0};
  const float brain[8]={2.5f,-2.5f,1.5f,-7.75f,1000,-1000,65536,.1f};
  const int half_values[8]={-2,3,-5,9,-11,15,-17,21};
  for (uint32_t i=0;i<8;++i) {
    in.a[X+i]=std::bit_cast<uint32_t>(x[i]);
    in.a[INT+i]=uint32_t(ints[i]);
    in.a[BF+i/2]|=uint32_t(to_bf(brain[i]))<<(16*(i%2));
    in.a[HF+i/2]|=uint32_t(to_hf(float(half_values[i])))<<(16*(i%2));
  }
  return in;
}

// The form in slot 0, and in slot 1 the same conversion through :f, which is documented.
Family one(const std::string& name, Probe probe) {
  Probe control=probe;
  control.name="via :f"; control.slot=1;
  return {name,1,128,operands(),{std::move(probe),std::move(control)},true};
}

// Eight packed 16-bit results.
template<class F>
Family halves(const std::string& name, F f) {
  return one(name,{name,0,4,[f](const Inputs& in, uint32_t, uint32_t* out) {
    for (uint32_t n=0;n<8;n+=2) out[n/2]=uint32_t(f(in,n))|(uint32_t(f(in,n+1))<<16);
  },0});
}
template<class F>
Family dwords(const std::string& name, F f) {
  return one(name,{name,0,8,[f](const Inputs& in, uint32_t, uint32_t* out) {
    for (uint32_t n=0;n<8;++n) out[n]=f(in,n);
  },0});
}
}

std::vector<Family> cross_families() {
  return {halves("bf_to_hf",[](const Inputs& in, uint32_t n) { return to_hf(bf(in,n)); }),
          halves("hf_to_bf",[](const Inputs& in, uint32_t n) { return to_bf(hf(in,n)); }),
          halves("d_to_bf",[](const Inputs& in, uint32_t n) { return to_bf(float(int32_t(in.a[INT+n]))); }),
          dwords("bf_to_d",[](const Inputs& in, uint32_t n) { return uint32_t(int32_t(bf(in,n))); }),
          dwords("mad_hf_bf",[](const Inputs& in, uint32_t n) {
            return std::bit_cast<uint32_t>(hf(in,n)+bf(in,n)*std::bit_cast<float>(in.a[X+n])); })};
}
}

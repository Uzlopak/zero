// Sequences Intel's compiler emits for other chips, forced onto the Arc 140T.
#include "lanes.hpp"
#include <cmath>

namespace zero::opcodes {
namespace {
float value(uint32_t v) { return std::bit_cast<float>(v); }
uint32_t bits_of(float v) { return std::bit_cast<uint32_t>(v); }

// Quotients and roots of these need rounding: full mantissas, both signs, a wide range of exponents.
Inputs operands() {
  Inputs in{std::vector<uint32_t>(32,0),std::vector<uint32_t>(32,0)};
  const float x[8]={1.f/3,3.14159274f,100.f,1e-3f,7.7f,12345.678f,.1f,1.99999988f};
  const float y[8]={3.f,7.f,-.3f,1.1f,-2.5e-3f,99.99f,3e5f,1.00000012f};
  for (size_t n=0;n<8;++n) { in.a[n]=bits_of(x[n]); in.a[8+n]=bits_of(y[n]); }
  return in;
}
}

Family xe2_divide_family() {
  return {"xe2_divide",1,256,operands(),{
    lane("invm(x,y)",0,[](Lane v) { return bits_of(1.f/value(v.x)); },.02f),
    lane("invm(y,x)",1,[](Lane v) { return bits_of(1.f/value(v.y)); },.02f),
    lane("early out",2,[](Lane) { return 0u; }),
    lane("Xe2 x/y",3,[](Lane v) { return bits_of(value(v.x)/value(v.y)); }),
    lane("Xe2 y/x",4,[](Lane v) { return bits_of(value(v.y)/value(v.x)); }),
    lane("Xe2 x/y, invm swapped",5,[](Lane v) { return bits_of(value(v.x)/value(v.y)); }),
    lane("Xe2 sqrt(x)",6,[](Lane v) { return bits_of(std::sqrt(value(v.x))); }),
    lane("flag read back",7,[](Lane) { return 1u; })},true};
}
}

namespace zero::opcodes {
namespace {
// F to HF, rounding up by chance: the low 13 bits of the second source are added to the mantissa, then it is cut.
uint32_t stochastic_half(uint32_t x, uint32_t random) {
  const uint32_t sign=(x>>16)&0x8000u;
  uint32_t magnitude=(x&0x7fffffffu)+(random&0x1fffu);
  if (magnitude<0x38800000u) return sign;                        // below the smallest normal HF: not probed
  if (magnitude>=0x47800000u) return sign|0x7c00u;
  return sign|((magnitude-0x38000000u)>>13);
}

// Values whose 13 cut bits differ, so the random bits decide the rounding.
Inputs chances() {
  Inputs in{std::vector<uint32_t>(32,0),std::vector<uint32_t>(32,0)};
  const uint32_t x[8]={0x3f801001,0xbf801fff,0x3f7fffff,0x40490fdb,0x3eaaaaab,0xc2c80800,0x3f800000,0x477fe000};
  const uint32_t random[8]={0x1fff,0x0001,0x1fff,0x0abc,0x1555,0x0800,0x1fff,0x0000};
  for (size_t n=0;n<8;++n) { in.a[n]=x[n]; in.a[8+n]=random[n]; }
  return in;
}

Family spliced(const char* name, Inputs in, Probe form) {
  return {name,1,256,std::move(in),{std::move(form),
          lane("copy of x (the kernel ran)",1,[](Lane v) { return v.x; })},true};
}

// Divisors that are not zero, every sign, a quotient and a remainder each.
Inputs dividends() {
  Inputs in{std::vector<uint32_t>(32,0),std::vector<uint32_t>(32,0)};
  const int32_t x[8]={100,-100,100,-100,7,2000000000,-2147483647,12345678}, y[8]={7,7,-7,-7,100,3,10,1000};
  for (size_t n=0;n<8;++n) { in.a[n]=uint32_t(x[n]); in.a[8+n]=uint32_t(y[n]); }
  return in;
}
uint32_t quotient(Lane v) { return uint32_t(int32_t(v.x)/int32_t(v.y)); }
uint32_t remainder(Lane v) { return uint32_t(int32_t(v.x)%int32_t(v.y)); }

// The kernel fills acc0 (by lane: 0x20000000+0x100*lane, or 500000.0+lane), zeroes f0.0, runs the instruction and reads
// r40, acc0 and f0.0 back. The spliced control is `mac`, which adds acc0 to a product without naming it.
Inputs counted() {
  Inputs in{std::vector<uint32_t>(32,0),std::vector<uint32_t>(32,0)};
  for (uint32_t n=0;n<8;++n) { in.a[n]=1000003+1000*n; in.a[8+n]=17+3*n; }
  return in;
}
template<class Mac,class Acc>
Family state(const char* name, Inputs in, Mac mac, Acc acc, float tolerance) {
  return {name,1,256,std::move(in),{lane("r40 (the control: mac)",0,mac,tolerance),lane("acc0",1,acc),
          lane("f0.0",2,[](Lane) { return 0u; }),lane("copy of x (the kernel ran)",3,[](Lane v) { return v.x; })},true};
}
}

std::vector<Family> spliced_families() {
  Inputs powers{std::vector<uint32_t>(32,0),std::vector<uint32_t>(32,0)};
  const float base[8]={2.f,3.f,10.f,.5f,7.7f,1.5f,100.f,1.0001f}, exponent[8]={3.f,.5f,-2.f,4.f,1.3f,10.f,.25f,1000.f};
  for (size_t n=0;n<8;++n) { powers.a[n]=bits_of(base[n]); powers.a[8+n]=bits_of(exponent[n]); }
  return {spliced("forced_mov",operands(),lane("mov (control of the splicing)",0,[](Lane v) { return v.x; })),
          spliced("forced_srnd",chances(),lane("srnd hf,f,f",0,[](Lane v) {
            return v.n<4 ? stochastic_half(v.all[2*v.n],v.all[8+2*v.n])|stochastic_half(v.all[2*v.n+1],v.all[9+2*v.n])<<16 : 0u; })),
          spliced("forced_pow",powers,lane("math function 10 (pow on Gen9)",0,[](Lane v) {
            return bits_of(std::pow(value(v.x),value(v.y))); },1e-3f)),
          spliced("forced_fdiv",operands(),lane("math function 9 (fdiv on Gen9)",0,[](Lane v) {
            return bits_of(value(v.x)/value(v.y)); },1e-3f)),
          // Both of function 11 land in two registers, so slot 1 is the remainder here, not the copy of x.
          {"forced_idiv",1,256,dividends(),{lane("math function 11, quotient",0,quotient),
                                            lane("math function 11, remainder",1,remainder)},true},
          spliced("forced_iqot",dividends(),lane("math function 12 (iqot)",0,quotient)),
          spliced("forced_irem",dividends(),lane("math function 13 (irem)",0,remainder)),
          // `mac` with :w sources as the control (with :d the second one counts with 17 bits, see region.cpp).
          state("forced_state",counted(),
                [](Lane v) { return 0x20000000u+0x100u*v.n+uint32_t(int32_t(int16_t(v.x))*int32_t(int16_t(v.y))); },
                [](Lane v) { return 0x20000000u+0x100u*v.n; },0),
          state("forced_state_f",operands(),
                [](Lane v) { return bits_of(value(v.x)*value(v.y)+(500000.f+float(v.n))); },
                [](Lane v) { return bits_of(500000.f+float(v.n)); },1e-6f),
          // a0.i points at r41.(7-i). The control `mov` takes one address and writes from r41.7 on; `smov` (106, only
          // before Xe in Intel's compiler) goes into its place in the variants.
          {"forced_smov",1,256,counted(),{
            lane("r40 (not written)",0,[](Lane) { return 0u; }),
            lane("r41",1,[](Lane v) { return v.n==7 ? v.all[0] : 0u; }),
            lane("r42",2,[](Lane v) { return v.n<7 ? v.all[v.n+1] : 0u; }),
            lane("copy of x (the kernel ran)",3,[](Lane v) { return v.x; })},true},
          // A load is under way, the placeholder is `sync.nop`, and a `mov` reads the load's register with no
          // dependency on it: a `sync` function that waits for sends gives x there, one that does not the old 0.
          {"forced_sync",1,256,counted(),{
            lane("the loaded register after sync.allwr",0,[](Lane v) { return v.x; }),
            lane("read right after the form (0: not waited)",1,[](Lane) { return 0u; }),
            lane("copy of x (the kernel ran)",2,[](Lane v) { return v.x; })},true}};
}
}

#include "core/test_support.hpp"
#include "probe.hpp"
#include <algorithm>
#include <array>
#include <bit>

int main() {
  using namespace zero::opcodes;
  using zero::test_require;
  const Family family=xe2_divide_family();
  test_require(family.on_request,"forced forms run only when named");
  const auto first=[&](const std::string& name, float x, float y) {
    const auto it=std::find_if(family.probes.begin(),family.probes.end(),[&](const Probe& p) { return p.name==name; });
    test_require(it!=family.probes.end(),"no probe "+name);
    Inputs in{std::vector<uint32_t>(32,0),std::vector<uint32_t>(32,0)};
    in.a[0]=std::bit_cast<uint32_t>(x); in.a[8]=std::bit_cast<uint32_t>(y);
    std::array<uint32_t,8> out{};
    it->expect(in,0,out.data());
    return out[0];
  };
  const auto bits=[](float v) { return std::bit_cast<uint32_t>(v); };
  test_require(first("Xe2 x/y",1,3)==bits(1.f/3.f) && first("Xe2 y/x",1,3)==bits(3.f),"correctly rounded quotients");
  test_require(first("Xe2 x/y, invm swapped",1,3)==bits(1.f/3.f),"the same quotient");
  test_require(first("Xe2 sqrt(x)",2,3)==bits(std::sqrt(2.f)),"correctly rounded root");
  test_require(first("invm(x,y)",4,5)==bits(.25f) && first("invm(y,x)",4,5)==bits(.2f),"the reciprocal of the first operand");
  test_require(first("flag read back",4,5)==1,"the control of the flag reading");

  // Instructions this GPU's assembler refuses, spliced in as bytes.
  const auto spliced=spliced_families();
  const std::array<const char*,11> forms{"forced_mov","forced_srnd","forced_pow","forced_fdiv","forced_idiv","forced_iqot","forced_irem","forced_state","forced_state_f","forced_smov","forced_sync"};
  test_require(spliced.size()==forms.size(),"eleven");
  for (size_t i=0;i<forms.size();++i) test_require(spliced[i].name==forms[i],forms[i]);
  for (size_t i=0;i<7;++i) test_require(spliced[i].on_request && spliced[i].probes.size()==2 && spliced[i].probes[1].slot==1,spliced[i].name+": the form and that it ran");
  const auto rounded=[&](uint32_t x, uint32_t random) {
    Inputs in{std::vector<uint32_t>(32,0),std::vector<uint32_t>(32,0)};
    in.a[0]=x; in.a[8]=random;
    std::array<uint32_t,8> out{};
    spliced[1].probes[0].expect(in,0,out.data());
    return out[0]&0xffff;
  };
  test_require(rounded(0x3f801001,0)==0x3c00 && rounded(0x3f801001,0x1fff)==0x3c01,"the random bits carry into the kept ones");
  test_require(rounded(0xbf801fff,1)==0xbc01 && rounded(0x3f7fffff,0x1fff)==0x3c00,"sign and exponent carry");
  const auto divided=[&](size_t family, size_t probe, uint32_t x, uint32_t y) {
    Inputs in{std::vector<uint32_t>(32,0),std::vector<uint32_t>(32,0)};
    for (size_t n=0;n<8;++n) { in.a[n]=x; in.a[8+n]=y; }
    std::array<uint32_t,8> out{};
    spliced[family].probes[probe].expect(in,0,out.data());
    return out[0];
  };
  const auto neg=[](int v) { return uint32_t(-v); };
  test_require(divided(3,0,bits(1),bits(4))==bits(.25f),"fdiv is x / y");
  test_require(divided(4,0,neg(100),7)==neg(14) && divided(4,1,neg(100),7)==neg(2),"idiv: quotient and remainder, toward zero");
  test_require(divided(5,0,100,neg(7))==neg(14) && divided(6,0,100,neg(7))==2,"iqot and irem alone");

  // The kernels that fill the accumulator first and read it and the flags afterwards; spliced: a `mac` as the control.
  for (size_t i=7;i<9;++i) test_require(spliced[i].on_request && spliced[i].probes.size()==4,spliced[i].name+": dst, acc, flags, x");
  const auto state=[&](size_t family, size_t probe, size_t lane) {
    std::array<uint32_t,8> out{};
    spliced[family].probes[probe].expect(spliced[family].inputs,0,out.data());
    return out[lane];
  };
  test_require(state(7,0,1)==0x20000100u+17963u*20u && state(7,1,1)==0x20000100u && state(7,2,0)==0 && state(7,3,1)==1001003u,"integer mac");
  test_require(state(8,1,2)==bits(500002.f) && state(8,0,0)==bits(std::bit_cast<float>(spliced[8].inputs.a[0])*std::bit_cast<float>(spliced[8].inputs.a[8])+500000.f),"float mac");

  // smov: the control is a `mov` through a0, whose entries point at r41 backwards; it writes from r41.7 on.
  test_require(spliced[9].on_request && spliced[9].probes.size()==4,"r40, r41, r42 and x");
  test_require(state(9,0,3)==0 && state(9,1,6)==0 && state(9,1,7)==1000003u,"one address, then on upwards");
  test_require(state(9,2,0)==1001003u && state(9,2,6)==1007003u && state(9,2,7)==0 && state(9,3,2)==1002003u,"and r42");

  // sync: a load is under way, the control is `sync.nop`, and the register it goes to is read at once: still 0.
  test_require(spliced[10].on_request && spliced[10].probes.size()==3,"loaded, read at once, x");
  test_require(state(10,0,1)==1001003u && state(10,1,1)==0 && state(10,2,1)==1001003u,"a nop does not wait for a load");
}

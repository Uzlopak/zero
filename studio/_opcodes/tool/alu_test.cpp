#include "core/test_support.hpp"
#include "probe.hpp"
#include <algorithm>
#include <array>
#include <bit>

namespace zero::opcodes {
namespace {
// Lane 0 of a probe for x, y, z (integers) and f, g, h (floats).
uint32_t first(const Family& family, const std::string& name, uint32_t x, uint32_t y=0, uint32_t z=0,
               float f=0, float g=0, float h=0) {
  const auto it=std::find_if(family.probes.begin(),family.probes.end(),[&](const Probe& p) { return p.name==name; });
  zero::test_require(it!=family.probes.end(),"no probe "+name);
  Inputs in{std::vector<uint32_t>(64,0),std::vector<uint32_t>(32,0)};
  in.a[0]=x; in.a[8]=y; in.a[16]=z;
  in.a[32]=std::bit_cast<uint32_t>(f); in.a[40]=std::bit_cast<uint32_t>(g); in.a[48]=std::bit_cast<uint32_t>(h);
  std::array<uint32_t,8> out{};
  it->expect(in,0,out.data());
  return out[0];
}
}
}

int main() {
  using namespace zero::opcodes;
  using zero::test_require;
  // The forms no shipped kernel runs have a kernel each, so that a hang says which. So do the 64-bit ones. The kernels
  // that hung the GPU run only when named.
  Family a=alu_family();
  test_require(!a.on_request && a.probes.size()==15,"the shipped forms share a kernel");
  for (const Family& one:alu_suspects()) {
    test_require(one.on_request==(one.name=="mul_dd"),one.name+": only the one that hung waits to be named");
    test_require(one.probes.size()==1 && one.probes[0].slot==0,one.name+": its own kernel");
    a.probes.push_back(one.probes[0]);
  }
  test_require(a.probes.size()==20,"five suspects");
  const auto wide=int64_families();
  test_require(wide.size()==3 && wide[0].name=="mul_q" && wide[1].name=="add_q" && wide[2].name=="mad_q","one a kernel");
  for (const Family& one:wide) test_require(one.on_request && one.probes.size()==1 && one.probes[0].slot==0,one.name);
  const uint32_t minus=0xffffffffu;
  test_require(first(a,"sel.l d",minus,1)==minus && first(a,"sel.ge d",minus,1)==1,"signed minimum and maximum");
  test_require(first(a,"csel",0,0,0,2,3,-1)==std::bit_cast<uint32_t>(2.f),"h below zero takes f");
  test_require(first(a,"cmp.l d",minus,1)==minus && first(a,"cmp.l d",1,minus)==0,"a mask of ones or zeros");
  test_require(first(a,"asr",0x80000000u,0,31)==minus && first(a,"shr",0x80000000u,0,31)==1,"sign or zero comes in");
  test_require(first(a,"add.sat",0x7fffffffu,1)==0x7fffffffu,"saturation");
  test_require(first(a,"mul d*w",3,0x1ffffu)==uint32_t(-3),"the low word, signed");
  test_require(first(a,"avg",1,2)==2 && first(a,"avg",0x7fffffffu,0x7fffffffu)==0x7fffffffu,"rounds up, no overflow");
  test_require(first(a,"mac",0,0,0,2,3,4)==std::bit_cast<uint32_t>(10.f),"f*g plus the accumulator");
}

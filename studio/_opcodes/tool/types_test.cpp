#include "core/test_support.hpp"
#include "probe.hpp"
#include <algorithm>
#include <array>
#include <bit>
#include <set>

namespace zero::opcodes {
namespace {
// What the probe expects from the family's own inputs.
std::array<uint32_t,16> want(const Family& family, const std::string& name) {
  const auto it=std::find_if(family.probes.begin(),family.probes.end(),[&](const Probe& p) { return p.name==name; });
  test_require(it!=family.probes.end(),"no probe "+name);
  std::array<uint32_t,16> out{};
  it->expect(family.inputs,0,out.data());
  return out;
}
uint32_t real(float v) { return std::bit_cast<uint32_t>(v); }

void layout(const Family& f) {
  std::set<uint32_t> taken;
  for (const auto& probe:f.probes)
    for (uint32_t i=0;i<(probe.words+7)/8;++i) {
      test_require(taken.insert(probe.slot+i).second,probe.name+" overlaps");
      test_require((probe.slot+i+1)*32<=f.thread_bytes,probe.name+" is past the output");
    }
}

void conversions(const Family& f) {
  test_require(want(f,"f->bf")[0]==0x3f823f80,"bf16 ties go to even");
  test_require(want(f,"f->hf")[1]==0x3c023c00,"fp16 ties go to even");
  test_require(want(f,"f->hf edge")[0]==0x7c007bff,"65504 is the largest fp16, 65520 rounds to infinity");
  test_require(want(f,"f->bf denorm")[0]>>16==1 && (want(f,"f->bf denorm")[1]&0xffff)==0,
               "2^-133 is the smallest bf16, half of it rounds to zero");
  test_require(want(f,"bf->f")[0]==real(2.f) && want(f,"bf->f hi")[0]==real(23.f),"lower and upper half");
  test_require(want(f,"bf<2>->f")[1]==real(5.f) && want(f,"bf->f 16")[15]==real(-53.f),"stride, sixteen lanes");
  test_require(want(f,"f->bf <2>")[0]==0x3f80,"one value a dword, the upper half stays zero");
}

// x = 1, -2; y = 8, 7; bf = 2, -3, 5, ... and from the ninth on 23.
void mads(const Family& f) {
  test_require(want(f,"mad bf src0")[0]==real(10.f),"bf + x*y");
  test_require(want(f,"mad bf src1")[0]==real(17.f) && want(f,"mad bf src2")[0]==real(17.f),"x + bf*y");
  test_require(want(f,"mad bf src2<2>")[1]==real(33.f),"every other value");
  test_require(want(f,"mad bf all")[0]==real(48.f),"bf[0] + bf[8]*bf[0]");
}
}
}

int main() {
  using namespace zero::opcodes;
  const Family f=types_family();
  layout(f);
  conversions(f);
  mads(f);
}

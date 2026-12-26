#include "core/test_support.hpp"
#include "probe.hpp"
#include <array>

// The expected values were read off the Arc 140T; the families state them as rules, so that a run checks the rules.
int main() {
  using namespace zero::opcodes;
  using zero::test_require;
  const std::vector<Family> families=region_families();
  test_require(families.size()==2 && families[0].name=="regions" && families[1].name=="mac_dd","two kernels");
  for (const Family& one:families) test_require(!one.on_request && one.probes.size()==4,one.name+": four forms, no hang");
  const auto at=[&](size_t family, size_t probe, size_t lane) {
    std::array<uint32_t,8> out{};
    families[family].probes[probe].expect(families[family].inputs,0,out.data());
    return out[lane];
  };
  // x = 1000003+1000*lane, y = 0x511+3*lane
  test_require(at(0,0,0)==0x42860000u && at(0,0,1)==0x422c0000u,"a float takes byte 4*lane of a packed byte source");
  test_require(at(0,1,0)==0x46848600u && at(0,1,1)==0x468c5600u,"a float takes word 2*lane of a packed word source");
  test_require(at(0,2,0)==0xf4754u && at(0,2,1)==0xf462bu && at(0,2,2)==0xf4f27u,"a byte second source is read as words");
  test_require(at(0,3,1)==2 && at(0,3,5)==2 && at(0,3,7)==6,"beside a dword, lane i takes nibble 2i of a vector");

  test_require(at(1,0,0)==0xdec06673u,"bit 16 of the second source is its sign");
  test_require(at(1,1,0)==0x21036673u,"bit 17 does not count");
  test_require(at(1,2,0)==0xd8c06673u && at(1,2,1)==0xe3067c5cu,"the first source counts with 32 bits");
  test_require(at(1,3,3)==0x20000300u,"mac leaves the accumulator");
}

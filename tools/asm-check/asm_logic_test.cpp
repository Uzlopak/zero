#include "core/test_support.hpp"
#include "asm_logic.hpp"
#include <string>
using namespace zero;

namespace {
std::optional<AsmLogic> of(const std::string& line) {
  const std::string code=line+"\n";
  const auto program=test_value(parse_asm(code));
  return test_value(asm_logic(program.code[0]));
}
}

int main() {
  const std::string two=" (1|M0) r20.0<1>:ud r10.0<0;1,0>:ud r11.0<0;1,0>:ud";
  test_require(of("and"+two)->table==0x8 && of("or"+two)->table==0xE && of("xor"+two)->table==0x6,"two inputs");
  const auto plain=*of("and"+two);
  test_require(plain.inputs==2 && plain.bytes.size()==4 && plain.bytes[0].slot==20*32 && plain.bytes[0].from[0]==10*32 &&
      plain.bytes[3].from[1]==11*32+3,"a byte from the same byte of each source");
  test_require(of("not (1|M0) r20.0<1>:ud r10.0<0;1,0>:ud")->table==0x1,"a not");
  test_require(of("and (1|M0) r20.0<1>:ud r10.0<0;1,0>:ud -r11.0<0;1,0>:ud")->table==0x2 &&
      of("and (1|M0) r20.0<1>:ud ~r10.0<0;1,0>:ud r11.0<0;1,0>:ud")->table==0x4,"a source inverted");
  const auto three=*of("bfn.0xCA (8|M0) r20.0<1>:ud r10.0<1;0>:ud r11.0<1;0>:ud r12.0<1>:ud");
  test_require(three.table==0xCA && three.inputs==3 && three.bytes.size()==32 && three.bytes[31].from[2]==12*32+31,"a bfn");
  // A word immediate is extended to the destination's width by its own signedness.
  const auto word=*of("and (1|M0) r20.0<1>:ud r10.0<0;1,0>:ud -16:w");
  test_require(word.bytes[0].from[1]==asm_logic_constant(0xF0) && word.bytes[3].from[1]==asm_logic_constant(0xFF),"a sign");
  const auto positive=*of("and (1|M0) r20.0<1>:ud r10.0<0;1,0>:ud 0xFF00:uw");
  test_require(positive.bytes[1].from[1]==asm_logic_constant(0xFF) && positive.bytes[2].from[1]==asm_logic_constant(0),"none");
  for (const std::string_view opaque:{
      "add (1|M0) r20.0<1>:ud r10.0<0;1,0>:ud r11.0<0;1,0>:ud",
      "and (1|M0) (ne)f0.0 r20.0<1>:ud r10.0<0;1,0>:ud r11.0<0;1,0>:ud",       // writes a flag too
      "and (1|M0) acc0.0<1>:ud r10.0<0;1,0>:ud r11.0<0;1,0>:ud",
      "and (1|M0) r20.0<1>:ud r10.0<0;1,0>:uw r11.0<0;1,0>:ud",                // another width
      "and (1|M0) r20.0<1>:ud r[a0.0]<0;1,0>:ud r11.0<0;1,0>:ud",
      "and (1|M0) r20.0<1>:ud r10.0<0;1,0>:ud f0.0<0;1,0>:uw",
      "bfn.0x80 (1|M0) r20.0<1>:ud -r10.0<0;0>:ud r11.0<0;0>:ud r12.0<0>:ud",  // bfn takes no modifier
      "mov (1|M0) r20.0<1>:ud r10.0<0;1,0>:ud",
      "shl (1|M0) r20.0<1>:ud r10.0<0;1,0>:ud 4:ud"})
    test_require(!of(std::string(opaque)),opaque);
}

#include "core/test_support.hpp"
#include "asm_access.hpp"
#include <string>
using namespace zero;

namespace {
AsmAccess access(std::string_view text) {
  // The jumps tried here need their label.
  const std::string code=std::string(text)+"\nL1:\n";
  const auto program=test_value(parse_asm(code));
  return test_value(asm_access(program.code.at(0)));
}
std::string list(const std::vector<uint32_t>& bytes) {
  std::string s;
  for (const uint32_t b:bytes) s+=(b<kAsmAddress ? std::to_string(b) : "a"+std::to_string(b-kAsmAddress))+" ";
  return s;
}
}

int main() {
  const auto add=access("add (2|M0) r1.0<1>:f r2.0<1;1,0>:f r3.1<0;1,0>:f");
  test_require(list(add.writes)=="32 33 34 35 36 37 38 39 " && add.reads.size()==12 && add.unit==AsmUnit::floating && add.banked,"a float add");
  test_require(add.sources.size()==2 && add.sources[0].first==2 && add.sources[1].first==3,"its register sources");
  test_require(access("mov (8|M0) r1.0<1>:d r2.0<1;1,0>:f").unit==AsmUnit::integer,"the result decides a conversion");
  test_require(access("mov (8|M0) r1.0<1>:f r2.0<1;1,0>:d").unit==AsmUnit::floating,"to float");
  test_require(access("mov (4|M0) r1.0<1>:uq r2.0<1;1,0>:uq").unit==AsmUnit::other,"64 bits");
  test_require(access("math.exp (8|M0) r1.0<1>:f r2.0<1;1,0>:f").unit==AsmUnit::none,"math waits by token");
  for (const std::string_view opaque:{"send.ugm (1|M0) r20 r2 null:0 0x0 0x02100500","dpas.8x8 (8|M0) r16:f null:f r32:hf r40.0:hf",
      "sync.allwr null","nop"}) {
    const auto a=access(opaque);
    test_require(a.opaque && a.reads.empty() && a.writes.empty(),opaque);
  }
  for (const std::string_view jump:{"jmpi L1","goto (8|M0) L1 L1","join (8|M0) L1","(f0.0) while (8|M0) L1","endif (8|M0) L1","illegal"})
    test_require(access(jump).boundary,jump);
  // A flag has a bit a lane: lanes 8-15 take the second byte of fR.S, lanes 16-31 the next subregister.
  const auto flags=[](const std::vector<uint32_t>& bytes) {
    std::vector<uint32_t> out;
    for (const uint32_t b:bytes) if (b>=kAsmFlag && b<kAsmFlag+16) out.push_back(b-kAsmFlag);
    return out;
  };
  using Bytes=std::vector<uint32_t>;
  test_require(flags(access("cmp (16|M0) (ne)f1.0 null<1>:ud r1.0<1;1,0>:ud r2.0<1;1,0>:ud").writes)==Bytes{4,5},"f1.0");
  test_require(flags(access("cmp (16|M16) (ne)f1.0 null<1>:ud r1.0<1;1,0>:ud r2.0<1;1,0>:ud").writes)==Bytes{6,7},"its upper half");
  test_require(flags(access("cmp (8|M0) (ne)f0.1 null<1>:ud r1.0<1;1,0>:ud r2.0<1;1,0>:ud").writes)==Bytes{2},"eight lanes, one byte");
  test_require(flags(access("cmp (8|M8) (ne)f0.0 null<1>:ud r1.0<1;1,0>:ud r2.0<1;1,0>:ud").writes)==Bytes{1},"the next eight");
  test_require(std::ranges::contains(flags(access("(W&f1.0) mov (16|M16) r1.0<1>:ud r2.0<1;1,0>:ud").guard),6u),
      "the guard of the upper half");
  // The address register is a register too: a0.n is two bytes, and an indirect operand reads it.
  const auto move=access("mov (1|M0) a0.2<1>:ud r2.0<0;1,0>:ud");
  test_require(list(move.writes)=="a8 a9 a10 a11 " && move.sources.empty()==false,"a0 as a destination");
  const auto through=access("add (8|M0) r[a0.4]<1>:f r2.0<1;1,0>:f r[a0.1]<1;1,0>:f");
  test_require(list(through.writes).empty() && list(through.reads).find("a2 a3 a8 a9 ")!=std::string::npos,"indirect operands read a0");
  const auto lanes=access("mov (4|M0) r1.0<1>:ud r[a0.2]<1,0>:ud");
  test_require(list(lanes.reads)=="a4 a5 a6 a7 a8 a9 a10 a11 ","one address a lane");
  test_require(access("mov (8|M0) r1.0<1>:ud r[a0.0]<4,1>:ud").reads.size()==4,"one address a group of four");
  return 0;
}

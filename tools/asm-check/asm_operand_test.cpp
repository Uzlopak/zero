#include "core/test_support.hpp"
#include "asm_operand.hpp"
#include <string>
using namespace zero;

namespace {
AsmOperand op(std::string_view text) { return test_value(parse_asm_operand(text)); }
// The byte offsets from the start of the register file, as a string.
std::string bytes(std::string_view text, uint32_t lanes, bool destination=false) {
  std::string s;
  for (const uint32_t b:test_value(asm_operand_bytes(op(text),lanes,destination))) s+=std::to_string(b)+" ";
  return s;
}
}

int main() {
  const auto r=op("r12.3<1;1,0>:ud");
  test_require(r.file==AsmFile::grf && r.reg==12 && r.sub==3 && r.region=="1;1,0" && r.type=="ud" && !r.indirect,"a register");
  test_require(op("-r10.0<1>:f").file==AsmFile::grf && op("(abs)r10.0<1>:f").reg==10 && op("-(abs)r10.0<1>:f").reg==10 &&
      op("~r10.0<1;0>:ud").reg==10 && op("(sat)r10.0<1>:f").reg==10,"modifiers");
  const auto send=op("r40:4");
  test_require(send.file==AsmFile::grf && send.reg==40 && send.type=="4","a send operand with its length");
  test_require(op("null:0").file==AsmFile::null && op("null").file==AsmFile::null && op("null<1>:ud").file==AsmFile::null &&
      op("null<1>:ud").region=="1" && op("null<1>:ud").type=="ud" && op("null:0").type=="0","null");
  const auto indirect=op("r[a0.4,32]<1;1,0>:f");
  test_require(indirect.file==AsmFile::grf && indirect.indirect && indirect.sub==4 && indirect.offset==32 && indirect.type=="f",
      "indirect");
  test_require(op("r[a0.15,-512]<1;1,0>:ud").offset==-512 && op("r[a0.0]<1>:ud").offset==0,"a negative offset, and none");
  test_require(op("a0.2<1>:uw").file==AsmFile::address && op("a0.2<1>:uw").sub==2,"the address register");
  test_require(op("acc0.0<1>:f").file==AsmFile::acc && op("f1.1").file==AsmFile::flag && op("f1.1<1>:uw").reg==1,"acc and flags");
  test_require(op("0x40:ud").file==AsmFile::immediate && op("-3:w").file==AsmFile::immediate && op("1.0:f").type=="f" &&
      op("0x02100500").file==AsmFile::immediate,"immediates");
  test_require(op("L123").file==AsmFile::label && op("LEnd").file==AsmFile::label,"labels");
  test_require(op("sr0.1<0;1,0>:ud").file==AsmFile::special && op("tm0.0<8;8,1>:ud").file==AsmFile::special &&
      op("cr0.0<1>:ud").file==AsmFile::special,"architecture registers");
  test_require(op("inf:f").file==AsmFile::immediate && op("-inf:f").type=="f" && op("qnan(0x3FFFFF):f").file==AsmFile::immediate &&
      op("snan(0x1):hf").type=="hf","float immediates written as words");
  test_require(op("r50.mme0<1>:f").reg==50 && op("r16.nomme<8;8,1>:f").region=="8;8,1","math macro registers");
  test_require(op("ip<0;1,0>:ud").file==AsmFile::special,"the instruction pointer");
  test_require(!parse_asm_operand("r12.0<1>x"),"something after the region is an error");
  test_require(!parse_asm_operand("r12.0<1:f"),"an open region is an error");
  test_require(!parse_asm_operand("(nonsense)"),"an unknown operand is an error");
  for (const std::string_view bad:{"r12.0<1>:fr49.0","r12.0<1>:","r12.0<1;1,0r2.0<1>:f","r12.0<>:f","0x1:udr5.0","0x10x2:ud",
      "0.0:f0.5:f","1.0.0:f","0x:ud","12ab:ud","1.0e:f","qnan(0x1:f","inf0:f","0x1:","40:40:ud","r40:4x0","r[a0.0]<1>:ff"})
    test_require(!parse_asm_operand(bad),bad);
  for (const std::string_view fine:{"r40:16","null:0","0x0240E580","4:w","1e-05:f","2.5e+10:f","1.:f","0X1F:ud","0x76543210:v",
      "snan(0x1):hf","r2.0:u4","r2.0:hf8"})
    test_require(!!parse_asm_operand(fine),fine);
  test_require(bytes("r1.0<1;1,0>:uw",4)=="32 33 34 35 36 37 38 39 ","packed words");
  test_require(bytes("r1.1<0;1,0>:ud",8)=="36 37 38 39 ","a scalar");
  test_require(bytes("r1.0<2>:uw",2,true)=="32 33 36 37 ","a destination stride");
  test_require(bytes("r1.0<2;1,0>:ub",2)=="32 34 ","a source stride");
  test_require(bytes("0x1:ud",8).empty() && bytes("a0.0<1>:uw",1).empty() && bytes("r[a0.0]<1;1,0>:f",8).empty(),"only direct registers");
  test_require(!parse_asm_operand("r1.0<1;x,0>:ud"),"a region that cannot be read is an error");
  return 0;
}

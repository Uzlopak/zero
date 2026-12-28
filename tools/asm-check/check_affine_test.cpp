#include "core/test_support.hpp"
#include "check_affine.hpp"
#include <string>
using namespace zero;

namespace {
AsmInfo grouped(uint32_t items=64) {
  AsmInfo info;
  info.group={items,1,1};
  info.local_ids=true;
  return info;
}
// The lanes' addresses of the last message of `text`.
std::vector<Affine> last(const std::string& text, const AsmInfo& info=grouped()) {
  const auto program=test_value(parse_asm(text));
  const auto found=test_value(asm_thread_facts(program,info)).addresses;
  for (size_t i=program.code.size();i-->0;)
    if (asm_message(program.code[i])) return found[i];
  return {};
}
const std::string kThread="(W) and (1|M0) r2.0<1>:ud r0.2<0;1,0>:ud 0xFF:ud\n";
std::string load(const std::string& address) { return "(W) send.slm (1|M0) r20 "+address+" null:0 0x0 0x0210C500\n"; }
const std::string kGather="send.slm (8|M0) r20 r10 null:0 0x0 0x02100500\n";
}

int main() {
  const auto own=last(kThread+"(W) shl (1|M0) r3.0<1>:ud r2.0<0;1,0>:ud 6:uw\n"
      "(W) add (1|M0) r4.0<1>:ud r3.0<0;1,0>:ud 0x100:ud\n"+load("r4"));
  test_require(own.size()==1 && own[0].step==64 && own[0].constant==256 && !own[0].sym,"64 bytes a thread from 256");
  const auto based=last(kThread+"(W) mul (1|M0) r3.0<1>:ud r2.0<0;1,0>:ud 32:uw\n"
      "(W) add (1|M0) r4.0<1>:ud r3.0<0;1,0>:ud r5.0<0;1,0>:ud\n"+load("r4"));
  test_require(based.size()==1 && based[0].step==32 && based[0].sym,"an argument as the base");
  // The same unknowns added give the same base, and another one does not.
  const auto again=last(kThread+"(W) mad (1|M0) r4.0<1>:ud r5.0<0;0>:ud r2.0<0;0>:ud 32:uw\n"+load("r4"));
  test_require(again.size()==1 && again[0].sym==based[0].sym && again[0].step==32,"mad");
  const auto other=last(kThread+"(W) add (1|M0) r4.0<1>:ud r5.1<0;1,0>:ud 0:ud\n"+load("r4"));
  test_require(other.size()==1 && other[0].sym!=based[0].sym,"another argument");

  const auto copied=last("(W) mov (8|M0) r2.0<1>:ud r0.0<1;1,0>:ud\n(W) shl (1|M0) r3.0<1>:ud r2.8<0;1,0>:ub 8:w\n"+
      load("r3"));
  test_require(copied.size()==1 && copied[0].step==256,"the low byte of a copy of r0.2");
  const auto first=last("(W) shr (1|M0) r3.0<1>:ud r1.0<0;1,0>:uw 3:uw\n(W) shl (1|M0) r4.0<1>:ud r3.0<0;1,0>:ud 4:uw\n"+
      load("r4"));
  test_require(first.size()==1 && first[0].step==16,"lane 0's local id");
  const auto masked=last("(W) and (1|M0) r3.0<1>:uw r0.4<0;1,0>:uw 0xFF:uw\n"
      "(W) mul (1|M0) r4.0<1>:ud r3.0<0;1,0>:uw 0x60:uw\n"+load("r4"));
  test_require(masked.size()==1 && masked[0].step==96,"the thread number as a word");
  const auto spaced=last("mov (8|M0) r3.0<1>:ud r1.0<1;1,0>:uw\nmov (8|M0) r10.0<2>:d r3.0<1;1,0>:d\n"
      "send.ugm (8|M0) r20 r10 null:0 0x0 0x04100580\n");
  test_require(spaced.size()==8 && spaced[3].constant==3 && spaced[3].step==8,"the low halves of 64-bit addresses");
  const auto floats=last(kThread+"(W) shl (1|M0) r3.0<1>:ud r2.0<0;1,0>:ud 6:uw\n(W) mov (1|M0) r4.0<1>:f r3.0<0;1,0>:f\n"+
      load("r4"));
  test_require(floats.size()==1 && floats[0].step==64,"copied as a float");
  const auto high=last(kThread+"(W) mul (1|M0) acc0.0<1>:ud r2.0<0;1,0>:ud 32:uw\n"
      "(W) mach (1|M0) r9.0<1>:ud r2.0<0;1,0>:ud 32:ud {AccWrEn}\n(W) mov (1|M0) r4.0<1>:ud acc0.0<0;1,0>:ud\n"+load("r4"));
  test_require(high.size()==1 && high[0].step==32,"the low half behind a mach");
  const auto bits=last("(W) mov (1|M0) r4.0<1>:f 0x10001400:f\n"+load("r4"));
  test_require(bits.size()==1 && bits[0].constant==0x10001400 && !bits[0].sym,"an address written as a float's bits");
  const auto decimal=last("(W) mov (1|M0) r4.0<1>:f 2.52497e-29:f\n"+load("r4"));
  test_require(decimal.size()==1 && decimal[0].constant==0x100007FC,"printed as a decimal");
  const auto least=last("(W) sel (1|M0) (lt)f0.0 r4.0<1>:ud r5.0<0;1,0>:ud r5.1<0;1,0>:ud\n"+load("r4"));
  test_require(least.size()==1 && least[0].sym && !least[0].joined,"the smaller of two arguments");
  const auto lanes=last("mov (8|M0) r3.0<1>:ud r1.0<1;1,0>:uw\nshl (8|M0) r10.0<1>:ud r3.0<1;1,0>:ud 2:uw\n"+kGather);
  test_require(lanes.size()==8 && lanes[0].step==32 && lanes[3].constant==12,"a dword a local id");
  const auto digits=last("mov (8|M0) r3.0<1>:uw 0x76543210:uv\nmov (8|M0) r10.0<1>:ud r3.0<1;1,0>:uw\n"+kGather);
  test_require(digits.size()==8 && digits[5].constant==5 && !digits[5].step,"lane numbers");

  test_require(last("(W) send.slm (1|M0) r5 r9 null:0 0x0 0x02108500\n"+load("r5")).empty(),"loaded from local memory");
  test_require(last(kThread+"(W) mul (1|M0) r4.0<1>:ud r2.0<0;1,0>:ud r2.0<0;1,0>:ud\n"+load("r4")).empty(),"a square");
  test_require(last("(f0.0) mov (1|M0) r4.0<1>:ud 0x40:ud\n"+load("r4")).empty(),"written only sometimes");
  // The first round of a loop is known, what it leaves behind is not.
  const std::string loop="(W) mov (1|M0) r4.0<1>:ud 0x40:ud\nL1:\n"+load("r4")+
      "(W) add (1|M0) r4.0<1>:ud r4.0<0;1,0>:ud 64:uw\n(W&f0.0) jmpi L1\n";
  const auto round=test_value(asm_thread_facts(test_value(parse_asm(loop)),grouped())).addresses;
  test_require(round[1].size()==1 && round[1][0].constant==64,"the first round");
  test_require(last(loop+load("r4")).empty(),"behind the loop");
  // Two ways that bring different values: one of the two, the same for all threads, and marked as such.
  const auto either=last("(W) mov (1|M0) r4.0<1>:ud 0x40:ud\n(W&f0.0) jmpi L1\n(W) mov (1|M0) r4.0<1>:ud 0x80:ud\nL1:\n"+
      load("r4"));
  test_require(either.size()==1 && either[0].joined && either[0].sym,"either of two");
  test_require(last(kThread+"(W) mov (1|M0) r4.0<1>:ud r2.0<0;1,0>:ud\n(W&f0.0) jmpi L1\n"
      "(W) mov (1|M0) r4.0<1>:ud 0x80:ud\nL1:\n"+load("r4")).empty(),"a thread number or not");
  // A 64-bit address by way of the accumulator, as compiled code builds it.
  const auto wide=last(kThread+"(W) mul (1|M0) acc0.0<1>:ud r2.0<0;1,0>:ud r5.0<0;1,0>:uw\n"
      "(W) mov (1|M0) r4.0<1>:ud acc0.0<0;1,0>:ud\n"+load("r4"));
  test_require(wide.empty(),"the thread number times an argument is not followed");
  const auto through=last("(W) mul (1|M0) acc0.0<1>:ud r5.0<0;1,0>:ud r5.1<0;1,0>:uw\n"
      "(W) mov (1|M0) r4.0<1>:ud acc0.0<0;1,0>:ud\n"+load("r4"));
  test_require(through.size()==1 && through[0].sym && !through[0].step,"the accumulator");
  return 0;
}

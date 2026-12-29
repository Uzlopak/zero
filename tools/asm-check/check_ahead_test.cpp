#include "core/test_support.hpp"
#include "check_ahead.hpp"
#include <string>
using namespace zero;

namespace {
std::vector<Finding> scan(const std::string& text, const AsmInfo& info=AsmInfo{}) {
  const auto program=test_value(parse_asm(text));
  return test_value(check_ahead(program,info));
}
// A load into r`into` of the addresses in r`from`.
std::string load(int token, int into, int from) {
  return "send.ugm (8|M0) r"+std::to_string(into)+" r"+std::to_string(from)+" null:0 0x0 0x02100500 {$"+std::to_string(token)+"}\n";
}
std::string wait(int token) { return "sync.nop null {$"+std::to_string(token)+".dst}\n"; }
std::string work(int count) {
  std::string out;
  for (int i=0;i<count;++i) out+="add (8|M0) r20.0<1>:f r30.0<1;1,0>:f r40.0<1;1,0>:f\n";
  return out;
}
const std::string next="add (8|M0) r11.0<1>:d r11.0<1;1,0>:d 32:w\n";
std::string loop(const std::string& body) { return "L1:\n"+body+"(W&f0.0) jmpi L1\n"; }
}

int main() {
  const std::string pair=load(1,10,11)+load(2,12,11)+wait(1)+wait(2)+work(4)+next;
  const auto found=scan(loop(pair));
  test_require(found.size()==1 && found[0].rule=="ahead" && found[0].level==AsmLevel::speed && found[0].line==2 && found[0].other==11 &&
      found[0].message=="a turn of the loop to line 11 does 5 instructions and waits for its own 2 loads of global memory, which "
      "take 300-500 clocks: their addresses do not come from loads, and 122 registers and 14 tokens are free to send the next "
      "turn's ahead","waits every turn");
  test_require(scan(load(1,10,11)+wait(1)+work(4)).empty(),"outside a loop");
  test_require(scan(loop(wait(1)+work(4)+next+load(1,10,11))).empty(),"the load is under way into the next turn");
  test_require(scan(loop(load(1,10,11)+wait(1)+work(4)+load(2,12,11)+next)+wait(2)).empty(),"one of the loads is carried over");
  test_require(scan(loop(pair+work(94))).size()==1 && scan(loop(pair+work(95))).empty(),"a turn that outlasts a load");
  // The next address is what was loaded: nothing to send before it is here.
  test_require(scan(loop(load(1,10,11)+wait(1)+"add (8|M0) r11.0<1>:d r10.0<1;1,0>:d r13.0<1;1,0>:d\n")).empty(),"a chain");
  test_require(scan(loop(load(1,10,11)+wait(1)+"mov (8|M0) r11.0<1>:d r14.0<1;1,0>:d\n"+
      "mov (8|M0) r14.0<1>:d r10.0<1;1,0>:d\n")).empty(),"a chain over a turn");
  test_require(scan(loop(load(1,10,11)+wait(1)+"mov (8|M0) r15.0<1>:d r10.0<1;1,0>:d\n"+
      "mov (8|M0) r15.0<1>:d r14.0<1;1,0>:d\nadd (8|M0) r11.0<1>:d r15.0<1;1,0>:d 32:w\n")).size()==1,"the register used again");
  // What is loaded decides whether there is a next turn.
  test_require(scan(loop(load(1,10,11)+wait(1)+"cmp (8|M0) (eq)f0.0 null<1>:d r10.0<1;1,0>:d 0:w\n"+next)+work(1)).empty(),"a search");
  std::string many;
  for (int i=0;i<9;++i) many+=load(i,50+i,11);
  test_require(scan(loop(many+"sync.allwr\n"+next)).empty(),"no tokens for another turn's loads");
  // Sixteen tokens with 256 registers too: the assembler refuses a higher one for this chip.
  AsmInfo large;
  large.grf=256;
  test_require(scan(loop(many+"sync.allwr\n"+next),large).empty(),"256 registers bring no more tokens");
  AsmInfo small;
  small.grf=1;
  test_require(scan(loop(pair),small).empty(),"no registers for another turn's loads");
  test_require(scan(loop("send.slm (8|M0) r10 r11 null:0 0x0 0x02100500 {$1}\n"+wait(1)+next)).empty(),"local memory");
  test_require(scan(loop("send.ugm (8|M0) null r11 r12:1 0x0 0x02000504 {$1}\n"+next)).empty(),"a store");
  test_require(scan(loop(pair+"sync.bar null 0x0\n")).empty(),"a barrier: the loads may have to stay behind it");
  // Only the loop inside is judged: what a turn of the outer one does is not known.
  test_require(scan("L0:\n"+load(1,10,11)+wait(1)+loop(work(2))+"(W&f0.1) jmpi L0\n").empty(),"a loop around a loop");
  return 0;
}

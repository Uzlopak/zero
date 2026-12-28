#include "core/test_support.hpp"
#include "check_latency_order.hpp"
#include <string>
using namespace zero;

namespace {
std::vector<Finding> scan(const std::string& text) {
  const auto program=test_value(parse_asm(text));
  return test_value(check_load_order(program));
}
std::string load(int token) { return "send.ugm (8|M0) r10 r11 null:0 0x0 0x02100500 {$"+std::to_string(token)+"}\n"; }
std::string work(int count) {
  std::string out;
  for (int i=0;i<count;++i) out+="add (8|M0) r20.0<1>:f r30.0<1;1,0>:f r40.0<1;1,0>:f\n";
  return out;
}
}

int main() {
  // Outside loops: a second load that does not depend on the first, asked for only after the first one is here.
  const std::string here="sync.nop null {$1.dst}\n",next="send.ugm (8|M0) r12 r13 null:0 0x0 0x02100500 {$2}\n",
      used="sync.nop null {$2.dst}\n";
  const auto turns=scan(load(1)+here+next+used);
  test_require(turns.size()==1 && turns[0].level==AsmLevel::report && turns[0].line==3 && turns[0].other==1 && turns[0].message==
      "asked for only after the load of line 1 is waited for, and its address does not come from it: send both first",
      "one load after the other");
  test_require(scan(load(1)+here+"add (8|M0) r13.0<1>:ud r13.0<1;1,0>:ud r10.0<1;1,0>:ud\n"+next+used).empty(),
      "the address comes from the first load");
  test_require(scan(load(1)+here+"mov (8|M0) r50.0<1>:ud r10.0<1;1,0>:ud\nadd (8|M0) r13.0<1>:ud r13.0<1;1,0>:ud r50.0<1;1,0>:ud\n"+
      next+used).empty(),"and through a copy");
  test_require(scan(load(1)+work(20)+here+next+used).empty(),"the first was asked for ahead");
  test_require(scan(load(1)+here+next+work(20)+used).empty(),"the second has work to hide behind");
  test_require(scan(load(1)+here+"send.ugm (1|M0) null r40 r41:1 0x0 0x0200C584 {$3}\n"+next+used).empty(),
      "a store in between");
  test_require(scan(load(1)+here+"L1:\n"+next+used).empty(),"a jump may enter between them");
  test_require(scan("L1:\n"+load(1)+here+next+used+"(W&f0.0) jmpi L1\n").empty(),"in a loop, which check_latency reads");
  return 0;
}

#include "core/test_support.hpp"
#include "check_hoist.hpp"
#include <string>
using namespace zero;

namespace {
std::vector<Finding> scan(const std::string& text) {
  const auto program=test_value(parse_asm(text));
  return test_value(check_hoist(program,AsmInfo{}));
}
const std::string kCopy="mov (8|M0) r10.0<1>:ud r20.0<1;1,0>:ud\n";
const std::string kUse="add (8|M0) r11.0<1>:ud r11.0<1;1,0>:ud r10.0<1;1,0>:ud\n";
const std::string kBack="(f0.0) jmpi L1\n";
std::string loop(const std::string& body) { return "L1:\n"+body+kBack; }
}

int main() {
  const auto one=scan(loop(kCopy+kUse));
  test_require(one.size()==1 && one[0].rule=="hoist" && one[0].level==AsmLevel::report && one[0].line==2 && one[0].other==4 &&
      one[0].message=="computes the same every round of the loop that line 4 closes: do it before the loop","a copy in a loop");
  const auto two=scan(loop(kCopy+"add (1|M0) r12.0<1>:ud r20.0<0;1,0>:ud 256:uw\n"+kUse));
  test_require(two.size()==1 && two[0].line==2 && two[0].message==
      "2 instructions of the loop that line 5 closes compute the same every round, the first here: do them before it",
      "one finding a loop");
  test_require(scan(loop("math.inv (8|M0) r10.0<1>:f r20.0<1;1,0>:f\n"+kUse)).size()==1,"math");
  test_require(scan(loop("mov (8|M0) r10.1<2>:uw r20.0<1;1,0>:uw\n"
      "mov (8|M0) r10.0<2>:uw r11.0<1;1,0>:uw\n"+kUse)).size()==1,"the other half of the dwords changes");
  test_require(scan(loop(kUse+kCopy)).empty(),"read before it is written");
  test_require(scan(kCopy+loop(kUse)).empty(),"outside the loop");
  test_require(scan(loop(kCopy+"add (8|M0) r20.0<1>:ud r20.0<1;1,0>:ud 1:uw\n")).empty(),"its source changes");
  test_require(scan(loop(kCopy+"mov (8|M0) r10.0<1>:ud r30.0<1;1,0>:ud\n")).empty(),"written twice");
  test_require(scan(loop("add (8|M0) r10.0<1>:ud r10.0<1;1,0>:ud 1:uw\n")).empty(),"a counter");
  test_require(scan(loop("(f1.0) "+kCopy+kUse)).empty(),"predicated");
  test_require(scan(loop("(f1.0) jmpi L2\n"+kCopy+"L2:\n"+kUse)).empty(),"a jump skips it in some rounds");
  test_require(scan(loop("(f1.0) jmpi L9\n"+kCopy+kUse)+"L9:\n"+kUse).empty(),"the loop may end before it");
  test_require(scan(loop(kCopy+kUse+"send.ugm (1|M0) r20 r5 null:0 0x0 0x02180500 {$1}\n")).empty(),"a load brings its source");
  test_require(scan(loop(kCopy+kUse+"send.ugm (1|M0) r20 r5 null:0 0x0 a0.2 {$1}\n")).empty(),"lengths in a register");
  test_require(scan(loop(kCopy+kUse+"dpas.8x8 (8|M0) r20.0:f r40.0:f r50.0:bf r60.0:bf {$1}\n")).empty(),"dpas writes it");
  test_require(scan(loop(kCopy+kUse+"mov (8|M0) r[a0.0]<1>:ud r30.0<1;1,0>:ud\n")).empty(),"an indirect write");
  test_require(scan(loop("mov (8|M0) r30.0<1>:ud r[a0.0]<1;1,0>:ud\n"+kCopy+kUse)).empty(),"an indirect read before it");
  test_require(scan(loop("mov (8|M0) r10.0<1>:ud acc0.0<1;1,0>:ud\n"+kUse)).empty(),"an accumulator");
  test_require(scan(loop("mul (8|M0) r10.0<1>:d r20.0<1;1,0>:d r21.0<1;1,0>:w {AccWrEn}\n"+kUse)).empty(),"it also writes acc");
  return 0;
}

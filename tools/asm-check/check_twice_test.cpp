#include "core/test_support.hpp"
#include "check_twice.hpp"
#include <string>
using namespace zero;

namespace {
std::vector<Finding> scan(const std::string& text) {
  const auto program=test_value(parse_asm(text));
  return test_value(check_twice(program,AsmInfo{}));
}
const std::string kSum="(W) add (8|M0) r14.0<1>:ud r21.0<1;1,0>:ud 4096:w\n";
const std::string kOther="(W) add (8|M0) r30.0<1>:ud r31.0<1;1,0>:ud 1:uw\n";
// Whether the second sum is reported with `between` before it.
bool again(const std::string& between, const std::string& second=kSum) { return !scan(kSum+between+second).empty(); }
}

int main() {
  const auto same=scan(kSum+kOther+kSum);
  test_require(same.size()==1 && same[0].rule=="twice" && same[0].level==AsmLevel::report && same[0].line==3 &&
      same[0].other==1 && same[0].message=="line 1 computed this into r14, which still holds it: drop this line",
      "the same register again");
  const auto moved=scan(kSum+"(W) add (8|M0) r15.0<1>:ud r21.0<1;1,0>:ud 4096:w\n");
  test_require(moved.size()==1 && moved[0].message=="line 1 computed this, and r14 still holds it: read it from there",
      "another register");
  test_require(scan("math.inv (8|M0) r10.0<1>:f r20.0<1;1,0>:f {@1,$1}\nmath.inv (8|M0) r11.0<1>:f r20.0<1;1,0>:f {@1,$2}\n")
      .size()==1,"math, whatever its token");

  test_require(!again("(W) add (8|M0) r21.0<1>:ud r21.0<1;1,0>:ud 1:uw\n"),"a source changes");
  test_require(!again("(W) mov (4|M0) r14.0<1>:ud r40.0<1;1,0>:ud\n"),"the result is overwritten");
  test_require(!again("sel (8|M0) (lt)f0.0 r21.0<1>:ud r40.0<1;1,0>:ud 127:ud\n"),"by a line with a condition");
  test_require(!again("(f1.0) mov (8|M0) r14.0<1>:ud r40.0<1;1,0>:ud\n"),"by a predicated line");
  test_require(!again("send.ugm (1|M0) r14 r5 null:0 0x0 0x02180500 {$1}\n"),"by a load");
  test_require(!again("dpas.8x8 (8|M0) r14.0:f r40.0:f r50.0:bf r60.0:bf {$1}\n"),"by dpas");
  test_require(!again("mov (8|M0) r[a0.0]<1>:ud r30.0<1;1,0>:ud\n"),"by an indirect write");
  test_require(again("mov (8|M0) r30.0<1>:ud r[a0.0]<1;1,0>:ud\n"),"an indirect read writes nothing unknown");
  test_require(!again("send.ugm (1|M0) r40 r5 null:0 0x0 a0.2 {$1}\n"),"by a load of a length kept in a register");
  test_require(!again("L1:\n"),"a label: another way in");
  test_require(!again("(f1.0) jmpi L2\n",kSum+"L2:\n"),"a jump");
  test_require(!again("(f1.0) goto (8|M0) L2 L2\n",kSum+"L2:\n"),"a lane leaves");

  test_require(!again("","add (8|M0) r14.0<1>:ud r21.0<1;1,0>:ud 4096:w\n"),"only one of them runs every lane");
  test_require(!again("","(W) add (8|M8) r14.0<1>:ud r21.0<1;1,0>:ud 4096:w\n"),"other mask bits");
  test_require(!again("","(W) add (4|M0) r14.0<1>:ud r21.0<1;1,0>:ud 4096:w\n"),"other lanes");
  test_require(!again("","(W) add (8|M0) r14.0<1>:ud r21.0<1;1,0>:ud 8192:w\n"),"another immediate");
  test_require(!again("","(W) add (8|M0) r14.0<1>:d r21.0<1;1,0>:d 4096:w\n"),"other types");
  test_require(!again("","(W) add (8|M0) r14.0<1>:ud -r21.0<1;1,0>:ud 4096:w\n"),"a negated source");
  test_require(!again("","(W) shl (8|M0) r14.0<1>:ud r21.0<1;1,0>:ud 4096:w\n"),"another opcode");
  test_require(scan("(W) shl (1|M0) r24.0<1>:ud r7.0<0;1,0>:ud 2:w\n(W) shl (1|M0) r24.0<1>:ud r7.1<0;1,0>:ud 2:w\n")
      .empty(),"another subregister");
  test_require(scan("(W) add (1|M0) r7.1<1>:ud r7.1<0;1,0>:ud 1:uw\n(W) add (1|M0) r7.1<1>:ud r7.1<0;1,0>:ud 1:uw\n")
      .empty(),"a counter");

  // Into another register it saves nothing where that register moves on by itself: a `mov` costs what the sum does.
  const std::string start="(W) add (1|M0) r14.0<1>:ud r5.0<0;1,0>:ud 0x80:uw\n(W) add (1|M0) r34.0<1>:ud r5.0<0;1,0>:ud 0x80:uw\n";
  test_require(scan(start).size()==1,"two starts");
  test_require(scan(start+"L1:\n(W) add (1|M0) r34.0<1>:ud r34.0<0;1,0>:ud 1:uw\n").empty(),"the second is advanced");
  test_require(scan(start+"L1:\n(W) add (1|M0) r14.0<1>:ud r14.0<0;1,0>:ud 1:uw\n").empty(),"the first is advanced");
  test_require(scan("(W) add (1|M0) r9.0<1>:d r2.5<0;1,0>:d 64:w\n(W) add (1|M0) r2.5<1>:d r2.5<0;1,0>:d 64:w\n").empty(),
      "a step of a counter");
  test_require(scan("math.inv (8|M0) r10.0<1>:f r20.0<1;1,0>:f {@1,$1}\nmath.inv (8|M0) r11.0<1>:f r20.0<1;1,0>:f {@1,$2}\n"
      "add (8|M0) r11.0<1>:f r11.0<1;1,0>:f r20.0<1;1,0>:f\n").size()==1,"math costs more than the mov that would replace it");

  const std::string copy="mov (8|M0) r10.0<1>:ud 0x0:ud\n";
  test_require(scan(copy+copy).empty(),"a mov is how a value gets into two places");
  const std::string guarded="(W&f1.0) add (8|M0) r14.0<1>:ud r21.0<1;1,0>:ud 4096:w\n";
  test_require(scan(guarded+kSum).empty()&&scan(kSum+guarded).empty(),"predicated");
  const std::string acc="add (8|M0) r10.0<1>:ud acc0.0<1;1,0>:ud r21.0<1;1,0>:ud\n";
  test_require(scan(acc+acc).empty(),"an accumulator source");
  const std::string wide="mul (8|M0) r10.0<1>:d r20.0<1;1,0>:d r21.0<1;1,0>:w {AccWrEn}\n";
  test_require(scan(wide+wide).empty(),"it also writes acc");
  const std::string through="mov (8|M0) r30.0<1>:ud r[a0.0]<1;1,0>:ud\n";
  test_require(scan("add (8|M0) r10.0<1>:ud r[a0.0]<1;1,0>:ud 1:uw\n"+through+
      "add (8|M0) r10.0<1>:ud r[a0.0]<1;1,0>:ud 1:uw\n").empty(),"an indirect source");
  return 0;
}

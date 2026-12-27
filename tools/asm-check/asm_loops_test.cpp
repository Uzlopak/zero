#include "core/test_support.hpp"
#include "asm_loops.hpp"
#include <string>
using namespace zero;

namespace {
// One character a line: 'L' in a loop, '.' not.
void is(std::string_view text, std::string_view want, std::string_view what) {
  std::string got;
  for (const bool in:lines_in_loops(text)) got+=in ? 'L' : '.';
  test_require(got==want,what);
}
const std::string a="        add (8|M0) r10.0<1>:f r12.0<1;1,0>:f 1.0:f\n";
const std::string end="(W)     send.gtwy (1|M0) null r112 null:0 0x0 0x02000010 {EOT,A@1}\n";
}

int main() {
  is(a+a,"..","straight code");
  is(a+"L1:\n"+a+"(W&f1.0) jmpi L1\n"+a,".LLL.","a backward jmpi");
  is(a+"L1:\n"+a+"(f0.1)  goto.b (16|M0)  L2  L1\nL2:\n        join (16|M0) L3\nL3:\n",".LLL...","goto.b: the second label is the loop's start");
  is("L1:\n"+a+"(f0.0) while (8|M0) L1\n"+a,"LLL.","while");
  is(a+"(W&f0.0) jmpi L1\n"+a+"L1:\n"+a,".....","a forward jump");
  // Code after the end that jumps back is no loop when the loop cannot reach it.
  is("(W&f0.0) jmpi Lside\nLback:\n"+a+end+"Lside:\n"+a+"(W)     jmpi Lback\n",".......","a side block that only returns");
  // Reached from inside the loop, it is part of it.
  is("L1:\n(W&f0.0) jmpi Lside\nLback:\n"+a+"(W&f0.1) jmpi L1\n"+end+"Lside:\n"+a+"(W)     jmpi Lback\n","LLLLL.LLL",
      "a side block of the loop");
  is("L1:\n"+a+"(W)     jmpi L1\n"+a,"LLL.","an unconditional jump has no way on");
  is("// jmpi L1\nL1:\n"+a,"...","a jump in a comment");
  return 0;
}

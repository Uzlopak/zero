#include "core/test_support.hpp"
#include "asm_cfg.hpp"
#include "asm_flow.hpp"
#include <string>
using namespace zero;

namespace {
// One character an instruction: 'L' in a loop, '.' not.
void loops(std::string_view text, std::string_view want, std::string_view what) {
  const auto program=test_value(parse_asm(text));
  std::string got;
  for (const bool in:asm_in_loops(program)) got+=in ? 'L' : '.';
  test_require(got==want,what);
}
std::vector<size_t> after(std::string_view text, size_t at) {
  const auto program=test_value(parse_asm(text));
  return asm_successors(program,at);
}
const std::string a="        add (8|M0) r10.0<1>:f r12.0<1;1,0>:f 1.0:f\n";
const std::string end="(W)     send.gtwy (1|M0) null r112 null:0 0x0 0x02000010 {EOT,A@1}\n";
using List=std::vector<size_t>;
}

int main() {
  test_require(after(a+a,0)==List{1} && after(a+a,1).empty(),"straight code");
  test_require(after(a+end+a,1).empty(),"the end message");
  const std::string branch=a+"(W&f0.0) jmpi L1\n"+a+"L1:\n"+a;
  test_require(after(branch,1)==List{3,2},"a conditional jmpi: the target and the next");
  test_require(after("(W)     jmpi L1\n"+a+"L1:\n"+a,0)==List{2},"an unconditional one has no way on");
  test_require(after("(f0.0) goto (8|M0) L1 L2\n"+a+"L1:\n"+a+"L2:\n"+a,0)==List{2,3,1},"both labels of a goto, and the next");
  test_require(after("join (8|M0) L1\n"+a+"L1:\n",0)==List{1},"a label at the end is no instruction");
  // A join jumps only when the thread arrives with no lane enabled.
  const std::string join="join (8|M0) Lout\n", out=a+"Lout:\n"+a;
  test_require(after("(W)     jmpi Ljoin\nLjoin:\n"+join+out,1)==List{2},"a thread with lanes runs on");
  test_require(after("(f0.0) goto (8|M0) Ljoin Ljoin\n"+a+"Ljoin:\n"+join+out,2)==List{3},"a goto's second label enables its lanes there");
  test_require(after("goto (8|M0) Ljoin Lout\nLjoin:\n"+join+out,1)==List{3,2},"all lanes wait at the second label");
  test_require(after("goto (8|M0) Lon Lout\nLon:\n"+a+join+out,2)==List{4,3},"no lane up to the join behind the jump");
  test_require(after("goto (8|M0) Ljoin Lafter\nLjoin:\n"+join+a+"Lout:\njoin (8|M0) Lafter\n"+a+"Lafter:\n"+a,3)==List{5,4},
      "a join jumps on with no lane");
  test_require(after("(f0.0) if (8|M0) Ljoin Ljoin\nLjoin:\n"+join+out,1)==List{3,2},"other jumps: not followed");
  loops(a+a,"..","no loop");
  loops(a+"L1:\n"+a+"(W&f1.0) jmpi L1\n"+a,".LL.","a backward jmpi");
  loops(a+"L1:\n"+a+"(W&f1.0)jmpi L1\n"+a,".LL.","a predicate written against its jmpi");
  loops(a+"L1:\n"+a+"(f0.1)  goto.b (16|M0)  L2  L1\nL2:\n        join (16|M0) L3\nL3:\n",".LL.","goto.b: the second label is the loop's start");
  loops("L1:\n"+a+"(f0.0) while (8|M0) L1\n"+a,"LL.","while");
  loops(a+"(W&f0.0) jmpi L1\n"+a+"L1:\n"+a,"....","a forward jump");
  // Code after the end that jumps back is no loop when the loop cannot reach it.
  loops("(W&f0.0) jmpi Lside\nLback:\n"+a+end+"Lside:\n"+a+"(W)     jmpi Lback\n",".....","a side block that only returns");
  // Reached from inside the loop, it is part of it.
  loops("L1:\n(W&f0.0) jmpi Lside\nLback:\n"+a+"(W&f0.1) jmpi L1\n"+end+"Lside:\n"+a+"(W)     jmpi Lback\n","LLL.LL",
      "a side block of the loop");
  loops("L1:\n"+a+"(W)     jmpi L1\n"+a,"LL.","an unconditional jump has no way on");
  loops("// jmpi L1\nL1:\n"+a,".","a jump in a comment");
  // The worklist: the union over all paths reaches the join, also around a cycle.
  std::unordered_map<uint64_t,AsmList> states;
  asm_flow(states,0,AsmList{1},[](uint64_t node, const AsmList& in, const auto& emit) {
    AsmList out=in;
    if (node==1) static_cast<void>(asm_join(out,AsmList{2}));
    if (node==0) { emit(1,out); emit(2,out); }
    if (node==1) emit(3,out);
    if (node==2) emit(3,AsmList{7});
    if (node==3) emit(1,out);
  });
  test_require(states.at(3)==AsmList{1,2,7} && states.at(1)==AsmList{1,2,7} && states.at(2)==AsmList{1},"a fixed point");
  return 0;
}

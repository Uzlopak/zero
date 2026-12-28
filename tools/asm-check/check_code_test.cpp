#include "core/test_support.hpp"
#include "check_code.hpp"
#include <string>
using namespace zero;

namespace {
std::vector<Finding> run(decltype(&check_jumps) rule, const std::string& text) {
  const auto program=test_value(parse_asm(text));
  return test_value(rule(program,AsmInfo{}));
}
const std::string kAdd="(W) add (8|M0) r20.0<1>:f r30.0<1;1,0>:f r40.0<1;1,0>:f\n";
std::string over(const std::string& body) { return "(W&f0.0) jmpi L1\n"+body+"L1:\n"+kAdd; }
}

int main() {
  const auto jump=run(check_jumps,over(kAdd+kAdd));
  test_require(jump.size()==1 && jump[0].rule=="jumps" && jump[0].level==AsmLevel::speed && jump[0].line==1,"a jump over two");
  test_require(run(check_jumps,over(kAdd+kAdd+kAdd+kAdd)).empty(),"a longer piece");
  test_require(run(check_jumps,over("(W) send.ugm (1|M0) r20 r10 null:0 0x0 0x0210C580 {$1}\n")).empty(),"a message");
  test_require(run(check_jumps,over("(W&f1.0) mov (8|M0) r20.0<1>:f r30.0<1;1,0>:f\n")).empty(),"already predicated");
  test_require(run(check_jumps,over("(W) cmp (1|M0) (eq)f0.0 null<1>:ud r2.0<0;1,0>:ud 0:uw\n")).empty(),"changes the flag");

  const auto logic=run(check_bfn,"and (8|M0) r10.0<1>:ud r11.0<1;1,0>:ud r12.0<1;1,0>:ud\n"
      "or (8|M0) r10.0<1>:ud r10.0<1;1,0>:ud r13.0<1;1,0>:ud\n");
  test_require(logic.size()==1 && logic[0].rule=="bfn" && logic[0].line==2 && logic[0].other==1,"and then or");
  // Of a chain the pairs do not share an instruction.
  const std::string more="or (8|M0) r10.0<1>:ud r10.0<1;1,0>:ud r13.0<1;1,0>:ud\n";
  test_require(run(check_bfn,more+more+more).size()==1,"three in a row are one pair and a rest");
  test_require(run(check_bfn,"and (8|M0) r10.0<1>:ud r11.0<1;1,0>:ud r12.0<1;1,0>:ud\n"
      "or (8|M0) r14.0<1>:ud r10.0<1;1,0>:ud r13.0<1;1,0>:ud\n").empty(),"the first result stays");
  const std::string first="and (8|M0) r10.0<1>:ud r11.0<1;1,0>:ud r12.0<1;1,0>:ud\n",last="or (8|M0) r10.0<1>:ud r10.0<1;1,0>:ud r13.0<1;1,0>:ud\n";
  const auto split=run(check_bfn,first+"add (8|M0) r20.0<1>:ud r21.0<1;1,0>:ud r22.0<1;1,0>:ud\n"+last);
  test_require(split.size()==1 && split[0].line==3 && split[0].other==1,"other work between them");
  test_require(run(check_bfn,first+"add (8|M0) r20.0<1>:ud r10.0<1;1,0>:ud r22.0<1;1,0>:ud\n"+last).empty(),
      "the result is read between");
  test_require(run(check_bfn,first+"mov (8|M0) r11.0<1>:ud r22.0<1;1,0>:ud\n"+last).empty(),"a source changes between");
  test_require(run(check_bfn,first+"L1:\n"+last).empty(),"a jump may enter between them");
  test_require(run(check_bfn,"and (8|M0) r10.0<1>:ud r11.0<1;1,0>:ud 0x007FFFFF:ud\n"
      "or (8|M0) r10.0<1>:ud r10.0<1;1,0>:ud 0x3F800000:ud\n").empty(),"bfn takes immediates of 16 bits");

  const std::string root="math.sqt (8|M0) r20.0<1>:f r30.0<1;1,0>:f\n";
  const auto math=run(check_math,"L1:\n"+root+"(W&f0.0) jmpi L1\n");
  test_require(math.size()==1 && math[0].rule=="math" && math[0].level==AsmLevel::speed && math[0].line==2,"the same every round");
  test_require(run(check_math,"L1:\n"+root+"add (8|M0) r30.0<1>:f r30.0<1;1,0>:f r40.0<1;1,0>:f\n(W&f0.0) jmpi L1\n").empty(),
      "its source changes");
  test_require(run(check_math,root).empty(),"outside loops");

  const std::string read="mov (8|M0) r20.0<1>:ud r[a0.0]<1;1,0>:ud\n";
  const auto indirect=run(check_indirect,"L1:\n"+read+"(W&f0.0) jmpi L1\n");
  test_require(indirect.size()==1 && indirect[0].rule=="indirect" && indirect[0].level==AsmLevel::report,"in a loop");
  test_require(run(check_indirect,read).empty(),"once");

  const std::string guarded="(W&f0.0) add (8|M0) r20.0<1>:f r30.0<1;1,0>:f r40.0<1;1,0>:f\n";
  std::string run16;
  for (int i=0;i<16;++i) run16+=guarded;
  const auto skip=run(check_skip,run16);
  test_require(skip.size()==1 && skip[0].rule=="skip" && skip[0].level==AsmLevel::report && skip[0].line==1,"16 under one flag");
  test_require(run(check_skip,run16.substr(guarded.size())).empty(),"15");
  test_require(run(check_skip,"(W&~f0.0) jmpi L1\n"+run16+"L1:\n"+kAdd).empty(),"already jumped over");
  std::string scalar;
  for (int i=0;i<16;++i) scalar+="(W&f0.0) add (1|M0) r20.0<1>:f r30.0<0;1,0>:f r40.0<0;1,0>:f\n";
  test_require(run(check_skip,scalar).empty(),"one lane: no lanes to ask");
  return 0;
}

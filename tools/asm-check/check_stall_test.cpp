#include "core/test_support.hpp"
#include "check_stall.hpp"
#include <string>
using namespace zero;

namespace {
std::vector<Finding> run(const std::string& text) {
  const auto program=test_value(parse_asm(text));
  return test_value(check_stall(program,AsmInfo{}));
}
std::string reg(int r) { return "r"+std::to_string(r); }
// `to` = `a` + `b`, one lane.
std::string add(int to, int a, int b) {
  return "add (1|M0) "+reg(to)+".0<1>:f "+reg(a)+".0<0;1,0>:f "+reg(b)+".0<0;1,0>:f\n";
}
// Eight terms added to `sum`, one after the other.
std::string chain(int sum, int terms) {
  std::string text;
  for (int i=0;i<8;++i) text+=add(sum,sum,terms+i);
  return text;
}
// `count` instructions that nothing else here needs.
std::string apart(int count) {
  std::string text;
  for (int i=0;i<count;++i) text+=add(80+i,60,61);
  return text;
}
std::string interleaved(int a, int b) {
  std::string text;
  for (int i=0;i<8;++i) text+=add(a,a,20+i)+add(b,b,30+i);
  return text;
}
bool found(const std::string& text) {
  const auto findings=run(text);
  return findings.size()==1 && findings[0].rule=="stall" && findings[0].level==AsmLevel::report;
}
}

int main() {
  const auto two=run(chain(10,20)+chain(11,30));
  test_require(two.size()==1 && two[0].line==1 && two[0].message.starts_with("up to ") &&
      two[0].message.contains(" clocks a thread once, in 1 stretch"),"one sum after the other");
  test_require(run(interleaved(10,11)).empty(),"already alternating");
  test_require(run(chain(10,20)).empty(),"one sum and nothing to put into it");
  test_require(found(chain(10,20)+apart(8)),"one sum with other work behind it");
  test_require(found(chain(10,20)+"(W) mov (1|M0) r50.0<1>:ud 0x0:ud\n"+chain(11,30)),"a mov between two sums");

  // Each reads the result of three lines before: still too soon.
  std::string near;
  for (int i=0;i<6;++i) near+=add(10,10,20+i)+add(70+i,60,61)+add(76+i,60,61);
  test_require(found(near+apart(1)+chain(11,30)),"waits from three lines back");

  // What a later line writes may not move above the line that reads the old value.
  std::string held=chain(10,20);
  for (int i=0;i<8;++i) held+=add(20+i,10,10);
  test_require(run(held).empty(),"the other work writes what the sum reads");

  test_require(run(chain(10,20)+"L1:\n"+apart(8)).empty(),"two stretches");
  test_require(run(chain(10,20)+"(W) send.slm (1|M0) r40 r41 null:0 0x0 0x0210C500 {$1}\n"+apart(8)).empty(),
      "a message between");
  test_require(run(chain(10,20)+"xor (1|M0) cr0.0<1>:ud cr0.0<0;1,0>:ud 0x30:uw\n"+apart(8)).empty(),
      "the rounding mode changes between");
  test_require(found(chain(10,20)+"(W) sync.nop null {A@1}\n"+apart(8)),"a wait of its own is no barrier");

  // Work between a global load and the wait for its data runs while the load is under way: it costs nothing there, and
  // moved behind the wait it did (dense_bf16_prefill, 2026-12-31: the order for it was 1 % slower).
  const std::string load="(W) send.ugm (1|M0) r48 r13 null:0 0x0 0x0240E580 {$1}\n", wait="(W) sync.nop null {$1.dst}\n";
  const std::string sums_before=chain(10,20)+chain(11,30);
  test_require(run(load+sums_before+wait+apart(8)).empty(),"behind a load's latency");
  test_require(run(load+sums_before+add(90,48,48).substr(0,add(90,48,48).size()-1)+" {$1.dst}\n").empty(),
      "the wait stands on the instruction that reads");
  test_require(found(load+sums_before),"a load that nothing here waits for");
  test_require(found(load+wait+sums_before),"behind the wait");
  test_require(found("(W) send.slm (1|M0) r48 r13 null:0 0x0 0x0210C500 {$1}\n"+sums_before+wait),
      "local memory answers too soon to hide it");
  std::string long_work;
  for (int i=0;i<4;++i) long_work+=chain(10,20)+chain(11,30);
  test_require(found(load+long_work+wait),"more work than the load takes");

  // The order behind a finding: every line of the stretch once, the second sum started before the first one ends.
  test_require(two[0].message.contains("asm-check --order 1 "),"the finding says how to print the order");
  const std::string sums=chain(10,20)+chain(11,30);
  const auto order=test_value(stall_order(test_value(parse_asm(sums)),3));
  auto sorted=order.lines;
  std::ranges::sort(sorted);
  test_require(order.first==1 && order.last==16 && order.moved<order.written && sorted.size()==16 && sorted.front()==1 &&
      sorted.back()==16 && sorted!=order.lines && order.lines[1]>8,"the better order of the stretch a line is in");
  test_require(!stall_order(test_value(parse_asm(sums)),99),"no stretch there");

  const auto looped=run("L1:\n"+chain(10,20)+chain(11,30)+"(W&f0.0) jmpi L1\n");
  test_require(looped.size()==1 && looped[0].message.contains(" clocks a thread in one turn of each loop, in 1 stretch"),"in a loop");
  return 0;
}

#include "core/test_support.hpp"
#include "check_lines.hpp"
#include <string>
using namespace zero;

namespace {
AsmInfo grouped() {
  AsmInfo info;
  info.group={64,1,1};
  info.local_ids=true;
  return info;
}
std::vector<Finding> run(decltype(&check_lines) rule, const std::string& text) {
  return test_value(rule(test_value(parse_asm(text)),grouped()));
}
// r4: the thread number times `bytes`, `plus` behind it.
std::string at(int bytes, int plus=0, std::string_view into="r4") {
  return "(W) and (1|M0) r2.0<1>:ud r0.2<0;1,0>:ud 0xFF:ud\n(W) mul (1|M0) r3.0<1>:ud r2.0<0;1,0>:ud "+
      std::to_string(bytes)+":uw\n(W) add (1|M0) "+std::string(into)+".0<1>:ud r3.0<0;1,0>:ud "+std::to_string(plus)+":uw\n";
}
const std::string kHalf="(W) send.ugm (1|M0) null r4 r10:1 0x0 0x0200C504\n";        // 32 bytes
const std::string kLine="(W) send.ugm (1|M0) r20 r4 null:0 0x0 0x0240D500\n";       // 64 bytes
}

int main() {
  const auto torn=run(check_lines,at(32)+kHalf);
  test_require(torn.size()==1 && torn[0].rule=="lines" && torn[0].level==AsmLevel::report,"two threads a line");
  test_require(run(check_lines,at(64)+kHalf).empty(),"a line each, half written");
  test_require(run(check_lines,at(64)+kHalf+at(64,32)+kHalf).empty(),"a line each, written in halves");
  test_require(run(check_lines,at(0)+kHalf).empty(),"one address for all is another matter");

  test_require(run(check_align,at(64)+kLine).empty(),"at a line");
  test_require(run(check_align,at(64,16)+"(W) send.slm (1|M0) r20 r4 null:0 0x0 0x0240D500\n").empty(),
      "local memory has no lines to cross");
  const auto split=run(check_align,at(64,16)+kLine);
  test_require(split.size()==1 && split[0].rule=="align" && split[0].level==AsmLevel::report,"16 bytes into it");
  // A message that only some threads run is aligned as far as those are: here the even ones, 64 bytes apart.
  const std::string even="(W) and (1|M0) (eq)f0.0 null<1>:ud r2.0<0;1,0>:ud 1:uw\n";
  const std::string store="send.ugm (1|M0) null r4 r10:2 0x0 0x0200D504\n";         // 64 bytes
  test_require(run(check_align,at(32)+"(W) "+store).size()==1,"every other thread starts inside a line");
  test_require(run(check_align,at(32)+even+"(W&f0.0) "+store).empty(),"only the even threads run it");
  test_require(run(check_align,at(32)+even+"(W&~f0.0) "+store).size()==1,"only the odd threads run it");
  // Compiled start code keeps the thread number in a byte of its own.
  const std::string byte="(W) mov (8|M0) r8.0<1>:ud r0.0<1;1,0>:ud\n(W) mov (1|M0) r9.24<2>:b r8.8<0;1,0>:b\n"
      "(W) and (1|M0) (eq)f0.0 null<1>:ud r9.24<0;1,0>:ub 1:uw\n";
  test_require(run(check_align,at(32)+byte+"(W&f0.0) "+store).empty(),"the even threads, told by that byte");
  test_require(run(check_align,at(32)+byte+"(W&~f0.0) "+store).size()==1,"and the odd ones");
  const auto odd=run(check_align,at(64,2)+kHalf);
  test_require(odd.size()==1 && odd[0].level==AsmLevel::warning,"a dword block at an odd word");
  const auto based=run(check_align,at(64,2)+"(W) add (1|M0) r4.0<1>:ud r4.0<0;1,0>:ud r5.0<0;1,0>:ud\n"+kHalf);
  test_require(based.size()==1 && based[0].level==AsmLevel::report,"behind a base nobody knows");
  return 0;
}

#include "core/test_support.hpp"
#include "check_file.hpp"
#include <algorithm>
#include <string>
using namespace zero;

namespace {
// The marks are tried on the findings of `forms`; other rules report on so small a file too.
std::vector<Finding> scan(std::string_view text, const Selection& selection={{"forms"}}) {
  const std::string code=std::string(text)+"\nL1:\n";           // a label for the jumps tried here
  const auto program=test_value(parse_asm(code));
  return test_value(check_asm(program,AsmInfo{},selection));
}
size_t failing(const std::vector<Finding>& findings) { return size_t(std::ranges::count_if(findings,asm_fails)); }
const std::string warned="mov (4|M0) r2.0<1>:ud 0xC080400:uv";
}

int main() {
  const auto plain=scan(warned+"\n");
  test_require(plain.size()==1 && plain[0].level==AsmLevel::warning && !failing(plain),"a warning does not fail");
  const auto marked=scan(warned+" // check-ok(forms): the upper half is not read\n");
  test_require(marked.size()==1 && !failing(marked) && marked[0].marked=="the upper half is not read","a mark gives a warning its reason");
  const auto error=scan("sync.host null // check-ok(forms): no\n");
  test_require(error.size()==1 && failing(error)==1 && error[0].marked.empty(),"an error cannot be marked away");
  const auto stale=scan("nop // check-ok(forms): was here\n");
  test_require(stale.size()==1 && stale[0].rule=="mark" && stale[0].line==1 && failing(stale)==1,"a stale mark");
  test_require(scan("nop // check-ok(pairs): x\n",{{"forms"}}).empty(),"a mark of a rule that did not run is not stale");
  const auto unknown=scan("nop // check-ok(typo): x\n",{{"forms"}});
  test_require(unknown.size()==1 && unknown[0].rule=="mark","a mark of no rule");
  test_require(scan(warned+"\n",{{"waits"}}).empty(),"only the rules asked for");
  const auto order=scan("brd (8|M0) L1\n"+warned+"\nsync.host null\n");
  test_require(order.size()==3 && order[0].line==1 && order[1].line==2 && order[2].line==3,"in line order");
  // A mark on the other line a finding names covers it too: one reason at a `send` for all the lines behind it.
  const std::string far="(W) send.ugm (1|M0) r20 r10 null:0 0x0 0x02100500 {$1} // check-ok(tokens): only the path without it\n"
      "(W&f0.0) jmpi LRead\nsync.nop null {$1.dst}\nLRead:\n(W) mov (8|M0) r30.0<1>:ud r20.0<1;1,0>:ud\n"
      "(W) mov (8|M0) r31.0<1>:ud r20.0<1;1,0>:ud\n";
  const auto covered=scan(far,{{"tokens"}});
  test_require(covered.size()==2 && !failing(covered) && covered[0].marked=="only the path without it" && covered[0].other==1,
      "a mark at the send");
  // Every finding shows on a plain run, those of level report too, and only an error fails it.
  const auto report=scan("L1:\n(W) add (8|M0) r90.0<1>:d r4.0<1;1,0>:d r68.0<1;1,0>:d\n(W&f0.0) jmpi L1\n",{{"banks"}});
  test_require(report.size()==1 && report[0].level==AsmLevel::report && !failing(report),"a report on a plain run");
  // Speed findings show on a plain run and do not fail it.
  const auto slow=scan("(W) add (8|M0) r90.0<1>:f r4.0<1;1,0>:f r68.0<1;1,0>:f\n",{{"banks"}});
  test_require(slow.size()==1 && slow[0].rule=="banks" && slow[0].level==AsmLevel::speed && !failing(slow) &&
      asm_level_name(slow[0].level)=="speed","a bank collision on a plain run");
  test_require(asm_rule("forms") && asm_rule("banks") && asm_rule("latency") && asm_rule("fusion") && asm_rule("serial") && asm_rule("lanes") && asm_rule("slots") && !asm_rule("mark") && !asm_rule(""),"the rules");
  return 0;
}

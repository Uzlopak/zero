#include "core/test_support.hpp"
#include "check_shared.hpp"
#include <string>
using namespace zero;

namespace {
std::vector<Finding> run(const std::string& text, bool fused=true) {
  const auto program=test_value(parse_asm(text));
  AsmInfo info;
  info.group={16,1,1};
  info.eufusion_off=!fused;
  return test_value(check_shared(program,info));
}
const std::string kLoad="(W) send.ugm (1|M0) r20 r10 null:0 0x0 0x0220D580 {$1}\n";
std::string loop(const std::string& address) { return address+"L1:\n"+kLoad+"(W&f1.0) jmpi L1\n"; }
}

int main() {
  const auto same=run(loop("(W) mov (1|M0) r10.0<1>:ud r2.0<0;1,0>:ud\n"));
  test_require(same.size()==1 && same[0].rule=="shared" && same[0].level==AsmLevel::speed && same[0].line==3,
      "an argument as the address");
  // r0.2 holds the thread's number: the two of a pair differ.
  test_require(run(loop("(W) mov (1|M0) r10.0<1>:ud r0.2<0;1,0>:ud\n")).empty(),"the thread number in the address");
  test_require(run("(W) mov (1|M0) r10.0<1>:ud r2.0<0;1,0>:ud\n"+kLoad).empty(),"once");
  test_require(run(loop("(W) mov (1|M0) r10.0<1>:ud r2.0<0;1,0>:ud\n"),false).empty(),"no pairs without fusion");
  const std::string word="(W) send.ugm (1|M0) r20 r10 null:0 0x0 0x0210C580 {$1}\n";
  const auto small=run("(W) mov (1|M0) r10.0<1>:ud r2.0<0;1,0>:ud\nL1:\n"+word+"(W&f1.0) jmpi L1\n");
  test_require(small.size()==1 && small[0].level==AsmLevel::report,"less than a cache line");
  return 0;
}

#include "core/test_support.hpp"
#include "check_contention.hpp"
#include <string>
using namespace zero;

namespace {
AsmInfo grouped() {
  AsmInfo info;
  info.group={64,1,1};
  info.local_ids=true;
  return info;
}
std::vector<Finding> found(const std::string& text, const AsmInfo& info=grouped()) {
  return test_value(check_contention(test_value(parse_asm(text)),info));
}
const std::string kSwap="(W) send.slm (1|M0) r19 r16 r22:2 0x0 0x02100512\n";
const std::string kExchange="(W) send.ugm (1|M0) r19 r16 r22:1 0x0 0x0210050B\n";
const std::string kPeek="(W) send.slm (1|M0) r20 r16 null:0 0x0 0x02100500\n";
const std::string kAdd="(W) send.ugm (1|M0) null r16 r22:1 0x0 0x0200050C\n";
std::string round(const std::string& body) { return "L1:\n"+body+"(W&f0.0) jmpi L1\n"; }
}

int main() {
  const auto spin=found(round(kSwap));
  test_require(spin.size()==1 && spin[0].rule=="contention" && spin[0].level==AsmLevel::report,"a lock taken blind");
  test_require(found(round(kExchange)).size()==1,"by an exchange");
  test_require(found(round(kPeek+kSwap)).empty(),"read first");
  test_require(found(kSwap).empty(),"tried once");
  test_require(found(round("(W) add (1|M0) r22.0<1>:ud r19.0<0;1,0>:ud 1:uw\n"+kSwap)).empty(),
      "an update computed every round");
  test_require(found(round("(W) mov (1|M0) r22.0<1>:ud 0x1:ud\n"+kSwap)).size()==1,"a lock's constants");

  const std::string one="(W) mov (1|M0) r16.0<1>:ud r9.0<0;1,0>:ud\n";
  const auto counter=found(one+kAdd);
  test_require(counter.size()==1 && counter[0].message.find("every thread")!=std::string::npos,"one counter for the group");
  const std::string own="(W) and (1|M0) r2.0<1>:ud r0.2<0;1,0>:ud 0xFF:ud\n(W) shl (1|M0) r16.0<1>:ud r2.0<0;1,0>:ud 2:uw\n";
  test_require(found(own+kAdd).empty(),"a counter a thread");
  const std::string zero=own+"(W) cmp (1|M0) (eq)f0.0 null<1>:ud r2.0<0;1,0>:ud 0x0:ud\n(W&~f0.0) jmpi SKIP\n"+one+kAdd+
      "SKIP:\n(W) nop\n";
  test_require(found(zero).empty(),"one thread of the group");
  test_require(found(one+kAdd,AsmInfo{}).empty(),"a group of unknown size");
  return 0;
}

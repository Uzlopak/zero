#include "core/test_support.hpp"
#include "asm_lanes.hpp"
#include <string>
using namespace zero;

namespace {
// The stride of the message on the last line.
std::optional<AsmStride> stride(const std::string& text, bool local_ids=false) {
  const auto program=test_value(parse_asm(text));
  AsmInfo info;
  info.local_ids=local_ids;
  return test_value(asm_strides(program,info)).back();
}
const std::string kIds="(W) mov (8|M0) r4.0<1>:uw 0x76543210:v\n";
const std::string kDwords="(W) add (8|M0) r15.0<1>:ud r5.3<0;1,0>:ud r4.0<1;1,0>:uw\n"
    "(W) shl (8|M0) r16.0<1>:ud r15.0<1;1,0>:ud 2:uw\n";
// r16 plus the pointer in r9, as the qwords of r20 and r21.
const std::string kWide="(W) addc (8|M0) r17.0<1>:ud r16.0<1;1,0>:ud r9.0<0;1,0>:ud {AccWrEn}\n"
    "(W) add (8|M0) r18.0<1>:ud acc0.0<1;1,0>:ud r9.1<0;1,0>:ud\n"
    "(W) mov (8|M0) r20.0<2>:ud r17.0<1;1,0>:ud\n(W) mov (8|M0) r20.1<2>:ud r18.0<1;1,0>:ud\n";
const std::string kGather="(W) send.ugm (8|M0) r19 r20 null:0 0x0 0x04100580 {$5}\n";
const std::string kSlm="(W) send.slm (8|M0) r19 r16 null:0 0x0 0x02100500 {$5}\n";
}

int main() {
  const auto wide=stride(kIds+kDwords+kWide+kGather);
  test_require(wide && wide->step==4 && !wide->scaled,"64-bit addresses four bytes apart");
  const auto local=stride("(W) shl (8|M0) r16.0<1>:ud r1.0<1;1,0>:uw 3:uw\n"+kSlm,true);
  test_require(local && local->step==8,"local ids of the payload");
  const auto same=stride("(W) mov (8|M0) r16.0<1>:ud r9.0<0;1,0>:ud\n"+kSlm);
  test_require(same && same->step==0,"one address for all lanes");
  const auto every=stride(kIds+"(W) mul (8|M0) r16.0<1>:ud r4.0<1;1,0>:uw r5.0<0;1,0>:uw\n"+kSlm);
  test_require(every && every->scaled,"a stride the host picks");
  // Beside a dword a lane takes nibble 2i: 0 2 4 6 0 2 4 6 is no progression.
  test_require(!stride("(W) mov (8|M0) r16.0<1>:ud 0x76543210:v\n"+kSlm),":v beside a dword");
  const auto looped=stride(kIds+kDwords+"L1:\n(W) add (8|M0) r16.0<1>:ud r16.0<1;1,0>:ud r5.0<0;1,0>:ud\n"+kSlm+
      "(W&f0.0) jmpi L1\n"+kSlm);
  test_require(looped && looped->step==4,"an address advanced in a loop keeps its stride");
  test_require(!stride(kIds+kDwords+"L1:\n"+kSlm+"(W) shl (8|M0) r16.0<1>:ud r16.0<1;1,0>:ud 1:uw\n(W&f0.0) jmpi L1\n"+kSlm),
      "a stride that changes from round to round");
  test_require(!stride(kIds+kDwords+"(W&f0.0) mov (8|M0) r16.0<1>:ud r9.0<0;1,0>:ud\n"+kSlm),"a predicated write");
  test_require(!stride(kIds+kDwords+"(W) mov (8|M0) r[a0.0]<1>:ud r9.0<0;1,0>:ud\n"+kSlm),"an indirect write");
  test_require(!stride(kIds+kDwords+"(W) send.ugm (1|M0) r16 r10 null:0 0x0 0x0210C580 {$1}\n"+kSlm),"a loaded address");
  // Sixteen lanes take their addresses from r30 and r31. A gap between the two, where the code shows one, is no progression.
  const std::string kWideSlm="(W) send.slm (16|M0) null r30 r40:2 0x0 0x04000504 {$5}\n";
  const std::string kHalf=kIds+"(W) shl (8|M0) r30.0<1>:ud r4.0<1;1,0>:uw 2:uw\n";
  const std::string kApart=kHalf+"(W) add (8|M0) r31.0<1>:ud r30.0<1;1,0>:ud 128:uw\n";
  const std::string kTogether=kHalf+"(W) add (8|M0) r31.0<1>:ud r30.0<1;1,0>:ud 32:uw\n";
  const std::string kBoth="(W) add (8|M0) r30.0<1>:ud r30.0<1;1,0>:ud 64:uw\n(W) add (8|M0) r31.0<1>:ud r31.0<1;1,0>:ud 64:uw\n";
  const auto next=stride(kTogether+kWideSlm);
  test_require(next && next->step==4,"two registers, one after the other");
  test_require(!stride(kApart+kWideSlm),"a gap between two registers");
  test_require(!stride(kApart+kBoth+kWideSlm),"the gap after both moved");
  test_require(!stride(kApart+"(W) add (16|M0) r30.0<1>:ud r30.0<1;1,0>:ud r9.0<0;1,0>:ud\n"+kWideSlm),
      "the gap after one instruction moved both");
  test_require(!stride(kApart+"(W) mov (16|M0) r34.0<1>:ud r30.0<1;1,0>:ud\n"
      "(W) send.slm (16|M0) null r34 r40:2 0x0 0x04000504 {$5}\n"),"the gap copied");
  const auto moved=stride(kTogether+kBoth+kWideSlm);
  test_require(moved && moved->step==4,"two registers moved by one add each");
  const auto spread=stride("(W) shl (16|M0) r30.0<1>:ud r1.0<1;1,0>:uw 2:uw\n"+kWideSlm,true);
  test_require(spread && spread->step==4,"one instruction writes both registers");
  const auto closed=stride(kApart+"(W) add (8|M0) r31.0<1>:ud r30.0<1;1,0>:ud 32:uw\n"+kWideSlm);
  test_require(closed && closed->step==4,"the gap written over");
  const auto ways=stride(kTogether+"(W&f0.0) jmpi L2\n(W) add (8|M0) r31.0<1>:ud r30.0<1;1,0>:ud 128:uw\nL2:\n"+kWideSlm);
  test_require(ways && ways->step==4,"a gap on one way only proves nothing");
  return 0;
}

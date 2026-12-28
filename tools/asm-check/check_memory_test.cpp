#include "core/test_support.hpp"
#include "check_memory.hpp"
#include <string>
using namespace zero;

namespace {
std::vector<Finding> run(decltype(&check_lanes) rule, const std::string& text) {
  const auto program=test_value(parse_asm(text));
  return test_value(rule(program,AsmInfo{}));
}
// r16: the lanes' ids times `bytes`.
std::string apart(int bytes) {
  return "(W) mov (8|M0) r4.0<1>:uw 0x76543210:v\n(W) mul (8|M0) r16.0<1>:ud r4.0<1;1,0>:uw "+std::to_string(bytes)+":uw\n";
}
const std::string kLoad="(W) send.slm (8|M0) r19 r16 null:0 0x0 0x02100500 {$5}\n";
const std::string kAdd="(W) send.ugm (8|M0) null r16 r22:1 0x0 0x0200050C\n";
}

int main() {
  const auto near=run(check_lanes,apart(4)+kLoad);
  test_require(near.size()==1 && near[0].rule=="lanes" && near[0].level==AsmLevel::speed && near[0].line==3,"neighbouring dwords");
  test_require(run(check_lanes,apart(4)+"(W&f0.0) send.slm (8|M0) r19 r16 null:0 0x0 0x02100500 {$5}\n").empty(),
      "a predicated gather stops at the end of a buffer");
  test_require(run(check_lanes,apart(8)+kLoad).empty(),"every other dword");
  // Bytes into dwords, and two components a lane, would need unpacking: only reported.
  const auto bytes=run(check_lanes,apart(1)+"(W) send.slm (8|M0) r19 r16 null:0 0x0 0x02100900 {$5}\n");
  test_require(bytes.size()==1 && bytes[0].level==AsmLevel::report,"neighbouring bytes");
  const auto far=run(check_lanes,apart(128)+"L1:\n"+kLoad+"(W&f0.0) jmpi L1\n");
  test_require(far.size()==1 && far[0].level==AsmLevel::report,"a cache line a lane");

  const auto set=run(check_lanes,apart(4096)+kLoad);
  test_require(set.size()==1 && set[0].level==AsmLevel::speed,"a cache set for all lanes");

  const auto bank=run(check_slm_banks,apart(64)+kLoad);
  test_require(bank.size()==1 && bank[0].rule=="slmbank" && bank[0].level==AsmLevel::speed &&
      bank[0].message=="SLM lanes 64 bytes apart: 8 dwords fall on one bank, 1 would with neighbours","one bank of 16");
  const auto half=run(check_slm_banks,apart(32)+kLoad);
  test_require(half.size()==1 && half[0].message.find("4 dwords")!=std::string::npos,"two banks");
  test_require(run(check_slm_banks,apart(4)+kLoad).empty() && run(check_slm_banks,apart(8)+kLoad).empty(),"different banks");
  test_require(run(check_slm_banks,"(W) mov (8|M0) r16.0<1>:ud r9.0<0;1,0>:ud\n"+kLoad).empty(),"one address is read once");

  const std::string one="(W) mov (8|M0) r16.0<1>:ud r9.0<0;1,0>:ud\n";
  const auto contended=run(check_atomics,one+kAdd);
  test_require(contended.size()==1 && contended[0].rule=="atomics" && contended[0].level==AsmLevel::speed,"one address");
  test_require(run(check_atomics,apart(4)+kAdd).empty(),"an address a lane");
  const auto repeated=run(check_atomics,"L1:\n"+apart(4)+kAdd+"(W&f0.0) jmpi L1\n");
  test_require(repeated.size()==1 && repeated[0].level==AsmLevel::report,"a global atomic every round");
  test_require(run(check_atomics,"L1:\n"+one+kAdd+"(W&f0.0) jmpi L1\n").size()==1,"one finding an instruction");
  const auto swaps=run(check_atomics,apart(4)+"L1:\n(W) send.ugm (8|M0) r19 r16 r22:2 0x0 0x02100512\n(W&f0.0) jmpi L1\n");
  test_require(swaps.size()==1 && swaps[0].message.find("compare")!=std::string::npos,"a compare-exchange loop");
  test_require(run(check_atomics,apart(4)+"(W) send.ugm (8|M0) r19 r16 r22:2 0x0 0x02100512\n").empty(),"one compare-exchange");
  const std::string local="(W) send.slm (8|M0) null r16 r22:1 0x0 0x0200050C\n";
  const auto counted=run(check_atomics,"L1:\n"+apart(4)+local+"(W&f0.0) jmpi L1\n");
  test_require(counted.size()==1 && counted[0].level==AsmLevel::report,"an SLM atomic every round");
  test_require(run(check_atomics,apart(4)+local).empty(),"one SLM atomic");
  return 0;
}

#include "asm_lanes.hpp"
#include "asm_cfg.hpp"
#include "asm_flow.hpp"
#include "asm_lanes_step.hpp"
#include "asm_message.hpp"

namespace zero {
Result<std::vector<std::optional<AsmStride>>> asm_strides(const AsmProgram& program, const AsmInfo& info) {
  std::vector<std::optional<AsmStride>> strides(program.code.size());
  if (program.code.empty()) return strides;
  std::unordered_map<uint64_t,AsmLanes> states;
  AsmLanes entry;
  // The local ids of the payload: a word a lane, one apart.
  if (info.local_ids) entry.registers[1]={AsmLaneKind::lanes,2,false,1};
  Status failed;
  asm_flow(states,0,entry,[&](uint64_t at, const AsmLanes& incoming, auto&& emit) {
    AsmLanes out=incoming;
    if (auto stepped=asm_lanes_step(program.code[at],out);!stepped) failed=std::move(stepped);
    for (const size_t next:asm_successors(program,at)) emit(next,out);
  });
  ZERO_CHECK(std::move(failed));
  for (const auto& [at,state]:states) {
    const auto message=asm_message(program.code[at]);
    if (!message) continue;
    const auto& address=program.code[at].operands[1];
    if (address.file!=AsmFile::grf || address.reg>=state.registers.size()) continue;
    const AsmLane& lane=state.registers[address.reg];
    // 64-bit addresses are the low dwords of qwords; narrower ones fill the register.
    const bool fits=message->address_bytes==8 ? lane.kind==AsmLaneKind::pair
        : lane.kind==AsmLaneKind::lanes && lane.bytes==message->address_bytes;
    // More lanes than one register of addresses holds: not where the code shows a gap between the registers.
    const uint32_t registers=(program.code[at].lanes*message->address_bytes+kRegisterBytes-1)/kRegisterBytes;
    bool gap=false;
    for (uint32_t r=address.reg+1;r<address.reg+registers && r<state.registers.size();++r) gap|=state.registers[r].gap;
    if (fits && !gap) strides[at]=AsmStride{lane.step,lane.scaled};
  }
  return strides;
}
}

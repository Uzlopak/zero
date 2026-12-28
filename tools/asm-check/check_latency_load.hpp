#pragma once
#include "asm_program.hpp"
#include <algorithm>

namespace zero {
// A thread issues an instruction every 2.6 clocks, and the address arithmetic of the next few loads alone takes 8 to 12.
// On kernels measured before and after loading ahead, 16 told the two apart and 8 did not.
inline constexpr size_t kLoadWork=16;

// A load from global memory, or an atomic that returns a value.
inline bool global_load(const AsmInstruction& in) {
  return in.opcode=="send.ugm" && in.token && !in.operands.empty() && in.operands[0].file==AsmFile::grf;
}
// Instructions that keep the thread busy while a load is under way.
inline bool works(const AsmInstruction& in) {
  return in.base!="send" && in.base!="sendc" && in.base!="sync" && in.base!="nop" && in.base!="jmpi";
}
// Waits for the load: by its token, or by taking the token for another message.
inline bool waits_for(const AsmInstruction& in, uint32_t token) {
  return std::ranges::contains(in.result_waits,token) || (in.base.starts_with("send") && in.token==token);
}
}

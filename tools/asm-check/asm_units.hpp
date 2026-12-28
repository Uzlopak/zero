#pragma once
#include "asm_program.hpp"

namespace zero {
// What the may-analyses follow: dwords of the register file, then the flag subregisters, the accumulators, the sixteen
// words of a0, and r0.2 as the thread payload brings it.
inline constexpr uint32_t kUnitFlag=4096, kUnitAcc=kUnitFlag+32, kUnitAddress=kUnitAcc+32, kUnitPayload=kUnitAddress+16,
    kUnits=kUnitPayload+1;
[[nodiscard]] inline bool asm_register_unit(uint32_t unit) { return unit<kUnitFlag; }
[[nodiscard]] inline uint32_t asm_flag_unit(uint32_t reg, uint32_t sub) { return kUnitFlag+(reg*2+sub)%32; }
// The units an operand covers, sorted, and those of them it covers completely. Indirect operands cover none. An a0
// without a type is the dword a send's extended descriptor takes.
struct AsmUnits { std::vector<uint32_t> touched, full; };
[[nodiscard]] Result<AsmUnits> asm_units(const AsmOperand& operand, uint32_t lanes, bool destination);
// The dwords of `count` whole registers from `reg`.
[[nodiscard]] std::vector<uint32_t> asm_whole(uint32_t reg, uint32_t count);
}

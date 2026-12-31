#pragma once
#include "asm_program.hpp"
#include <array>
#include <optional>

namespace zero {
// An input of a bitwise function: a register byte (asm_uses.hpp numbering), or the constant byte `value` as -1-value.
inline constexpr int32_t asm_logic_constant(uint32_t value) { return -1-int32_t(value); }
// One byte a bitwise instruction writes and the bytes it is made of, src0 first.
struct AsmLogicByte { uint32_t slot=0; std::array<int32_t,3> from{}; };
// Bit b of a written byte is bit `table>>index` of one, where bit i of the index is bit b of input i. That is how a bfn
// numbers its function: src0 is 0xAA, src1 0xCC and src2 0xF0.
struct AsmLogic { uint8_t table=0; uint32_t inputs=0; std::vector<AsmLogicByte> bytes; };
// `and`, `or`, `xor`, `not` and `bfn` between registers and immediates, byte by byte in the order of the slots written.
// Nothing for every other instruction, and for one whose result is not that: a condition's flag, an accumulator, a source
// of another width or a pointer. The predicate is left to the caller. A minus or tilde on a source is a bitwise not.
[[nodiscard]] Result<std::optional<AsmLogic>> asm_logic(const AsmInstruction& in);
}

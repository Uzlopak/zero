#pragma once
#include "asm_program.hpp"

namespace zero {
// The register bytes one instruction reads and writes, messages included, in one dense numbering: the register file
// first (32 bytes a register, 256 of them), then the flags, the accumulators and a0.
inline constexpr uint32_t kSlotFlag=256*32, kSlotAcc=kSlotFlag+64, kSlotAddress=kSlotAcc+16*32, kSlots=kSlotAddress+32;
// Reads that no source names: the predicate's flag, and what an instruction takes without saying, such as mac's
// accumulator or the a0 of an indirect destination.
inline constexpr uint32_t kReadGuard=100, kReadImplicit=101;
struct AsmRead { uint32_t operand=0; std::vector<uint32_t> slots; };   // slots in lane order, sorted
struct AsmUse {
  std::vector<AsmRead> reads;
  std::vector<uint32_t> writes;   // sorted
  bool predicated=false;          // lanes without the predicate keep the old value
  bool unknown=false;             // names registers through a0, or takes its descriptor from one: not all are listed
};
// One for each instruction.
[[nodiscard]] Result<std::vector<AsmUse>> asm_uses(const AsmProgram& program);
// The last instruction of the stretch from `first` with one way in and one way out.
[[nodiscard]] size_t asm_block_end(const AsmProgram& program, size_t first);
// Instructions `first` to `last` that the lanes arriving at `arrival` did not run, though their thread may have: what
// lies between a goto and its target, or the rounds of a loop after a lane left it.
struct AsmSkip { size_t branch=0, arrival=0, first=0, last=0; };
[[nodiscard]] std::vector<AsmSkip> asm_skips(const AsmProgram& program);
// Whether anything reads what the instruction at `at` writes to registers before it is all written again; the line
// `except` does not count.
[[nodiscard]] bool asm_result_read(const AsmProgram& program, const std::vector<AsmUse>& uses, size_t at,
    size_t except=SIZE_MAX);
}

#pragma once
#include "asm_program.hpp"

namespace zero {
// The unit an instruction runs in. `other` is a mix whose unit the types do not tell; `none` waits by token (math) or is not in order.
enum class AsmUnit { integer, floating, other, none };
// The bytes of flags, accumulators and a0 follow those of the register file: fR.S:uw is at kAsmFlag+4R+2S, accN at
// kAsmAccumulator+32N, a0.n:uw at kAsmAddress+2n.
inline constexpr uint32_t kAsmFlag=1u<<16, kAsmAccumulator=1u<<17, kAsmAddress=1u<<20;
// The registers one instruction of an in-order pipe reads and writes, as sorted byte addresses, 32 to a register.
struct AsmAccess {
  bool boundary=false;   // a jump
  bool opaque=false;     // messages, dpas, sync and nop
  // Of jumps and opaque instructions only the guarding flag is followed.
  AsmUnit unit=AsmUnit::none;
  std::vector<uint32_t> reads, writes;
  // The flag the predicate reads, apart from `reads`: the hardware holds the instruction back for it itself.
  std::vector<uint32_t> guard;
  // The first and last register of each register source, in order; `banked` marks the instructions whose bank collisions
  // were timed (add, mul, mad, sel, csel, cmp, add3, bfn, dp4a, the shifts and the logical `and`, `or` and `xor`).
  struct Source { uint32_t first=0, last=0; };
  std::vector<Source> sources;
  bool banked=false;
};
[[nodiscard]] Result<AsmAccess> asm_access(const AsmInstruction& instruction);
}

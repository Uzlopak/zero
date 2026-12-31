#pragma once
#include "asm_graph.hpp"
#include "asm_uses.hpp"
#include <map>
#include <optional>

namespace zero {
inline constexpr size_t kAsmNoEffect=~size_t(0);
// One program as the values flow through it. `effect` numbers the instructions that do more than compute a value
// (messages, jumps and the like), kAsmNoEffect elsewhere; a `copy` passes the values of its source on.
struct AsmValueFlow {
  const AsmProgram& program;
  const std::vector<AsmUse>& uses;
  const std::vector<size_t>& effect;
  const std::vector<bool>& copy;
};
// An integer `add` or `add3` that only sums: no condition, saturation, accumulator or modifier but a minus.
[[nodiscard]] bool asm_integer_sum(const AsmInstruction& instruction);
// The value of an integer immediate, extended to 32 bits by its type.
[[nodiscard]] std::optional<uint32_t> asm_sum_constant(const AsmOperand& operand);
// Everything of a line but its register numbers, its waits and tokens, and the flag that guards it.
[[nodiscard]] std::string asm_shape(const AsmInstruction& instruction);
// Adds the program's values to `graph` and returns, for each effect, the nodes of each byte of each operand it reads
// (kReadGuard and kReadImplicit among them). Each lane goes its own way, and `(W)` writes of a stretch a lane did not
// run can still reach its registers. `effects` is the number of effects. One no lane reaches has no sources. Two
// programs added to one graph get equal values for equal expressions, their blocks matched in order.
[[nodiscard]] Result<std::vector<std::map<uint32_t,std::vector<uint32_t>>>> asm_source_values(const AsmValueFlow& flow,
    size_t effects, AsmGraph& graph);
}

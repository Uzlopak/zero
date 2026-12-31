#pragma once
#include "asm_program.hpp"
#include "check_finding.hpp"

namespace zero {
struct RenameReport {
  std::vector<Finding> findings;   // an error for each source that has another value, a warning for what is not followed
  size_t compared=0;               // sources compared
  size_t effects=0;                // messages, jumps and the like, matched one to one
  size_t copies_before=0, copies_after=0;   // plain `mov`s: they only pass values on
};
// Whether every message, jump and other effect of `after` gets the values it gets in `before`: for a copy that renames
// registers, changes the order of independent instructions, or computes the same another way. A value is the expression
// that made it, so another opcode, type or region is another value, but:
//   - a plain `mov` passes its source on;
//   - an accumulator operand of type :f is a register like any other (it holds the same 32 bits);
//   - a float minimum or maximum (`sel` with (lt) or (ge)) may be bracketed in any way, and one of magnitudes (abs) in
//     any order that keeps the first and the last value;
//   - `sel` by a predicate is a predicated write over its second source;
//   - integer `add`s and `add3`s are one sum: any order and bracketing, constants added up (no condition or saturation).
// The effects themselves must be the same, in the same order: refused otherwise. Each lane is followed along its own
// way, and `(W)` writes that run while a lane waits reach that lane too. Waits are not compared: the `waits` and
// `tokens` rules check them. `(W)` reads of lanes that are off are not followed.
[[nodiscard]] Result<RenameReport> check_renamed(const AsmProgram& before, const AsmProgram& after);
}

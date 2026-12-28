#pragma once
#include "asm_program.hpp"
#include "check_finding.hpp"

namespace zero {
struct RenameReport {
  std::vector<Finding> findings;   // an error for each source that has another value, a warning for what is not followed
  size_t compared=0;               // sources compared
  size_t renamed=0;                // lines whose registers differ
  size_t copies_before=0, copies_after=0;   // plain `mov`s: they pass values on and are not matched
};
// Whether every source of every instruction of `after` has the value it has in `before`: for a copy that renames
// registers and drops or adds plain `mov`s. Each lane is followed along its own way, and `(W)` writes that run while a
// lane waits reach that lane too. Waits are not compared: the `waits` and `tokens` rules check them. Any other
// difference between the two is a failure, except that two lines of one shape that changed places show as differences.
// `(W)` reads of lanes that are off are not followed.
[[nodiscard]] Result<RenameReport> check_renamed(const AsmProgram& before, const AsmProgram& after);
}

#pragma once
#include "asm_info.hpp"
#include "asm_program.hpp"
#include "check_finding.hpp"
#include <vector>

namespace zero {
// A global load in a loop whose address is the same in both threads of a fused pair: each of them fetches the bytes, and
// a line missing in L1 goes to L2 once for each. Follows the thread number as the `pairs` rule does. A speed finding
// only in a loop with a `dpas`; a report below a cache line, behind a predicate that may differ between the two, where
// the lines are asked for ahead, and in every other loop.
[[nodiscard]] Result<std::vector<Finding>> check_shared(const AsmProgram& program, const AsmInfo& info);
}

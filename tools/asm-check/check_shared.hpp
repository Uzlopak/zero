#pragma once
#include "asm_info.hpp"
#include "asm_program.hpp"
#include "check_finding.hpp"
#include <vector>

namespace zero {
// A global load in a loop whose address is the same in both threads of a fused pair: each of them fetches the bytes, and
// a line missing in L1 goes to L2 once for each. Follows the thread number as the `pairs` rule does. Below a cache line a
// report only.
[[nodiscard]] Result<std::vector<Finding>> check_shared(const AsmProgram& program, const AsmInfo& info);
}

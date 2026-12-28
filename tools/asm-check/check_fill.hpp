#pragma once
#include "asm_info.hpp"
#include "asm_program.hpp"
#include "check_finding.hpp"
#include <vector>

namespace zero {
// An SLM store in a loop that only one thread of the group runs, behind a jump or a predicate on the thread number.
[[nodiscard]] Result<std::vector<Finding>> check_fill(const AsmProgram& program, const AsmInfo& info);
}

#pragma once
#include "asm_info.hpp"
#include "asm_program.hpp"
#include "check_finding.hpp"
#include <vector>

namespace zero {
// Report: `dpas` that adds to the sum of the `dpas` before it although another chain could run between them. The other
// instructions, whose costs are timed, are `stall`'s.
[[nodiscard]] Result<std::vector<Finding>> check_chain(const AsmProgram& program, const AsmInfo& info);
}

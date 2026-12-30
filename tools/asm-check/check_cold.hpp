#pragma once
#include "asm_info.hpp"
#include "asm_program.hpp"
#include "check_finding.hpp"
#include <vector>

namespace zero {
// Conditional jumps in loops over 64 instructions or more, one finding a file: a rare piece there lies in the hot path
// (report). A jump whose piece holds another jump to the same label is left out, as an early exit of an unrolled loop.
[[nodiscard]] Result<std::vector<Finding>> check_cold(const AsmProgram& program, const AsmInfo& info);
}

#pragma once
#include "asm_info.hpp"
#include "asm_program.hpp"
#include "check_finding.hpp"
#include <vector>

namespace zero {
// Conditional jumps in loops over 64 instructions or more, one finding a file: a rare piece there lies in the hot path
// (report).
[[nodiscard]] Result<std::vector<Finding>> check_cold(const AsmProgram& program, const AsmInfo& info);
}

#pragma once
#include "asm_info.hpp"
#include "asm_program.hpp"
#include "check_finding.hpp"
#include <vector>

namespace zero {
// Arithmetic of a loop that gives the same value every round: one finding a loop (report).
[[nodiscard]] Result<std::vector<Finding>> check_hoist(const AsmProgram& program, const AsmInfo& info);
}

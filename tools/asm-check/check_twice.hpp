#pragma once
#include "asm_info.hpp"
#include "asm_program.hpp"
#include "check_finding.hpp"
#include <vector>

namespace zero {
// Arithmetic that gives a value some register still holds (report). Straight stretches only: between two labels or jumps.
[[nodiscard]] Result<std::vector<Finding>> check_twice(const AsmProgram& program, const AsmInfo& info);
}

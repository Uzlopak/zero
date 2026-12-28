#pragma once
#include "asm_info.hpp"
#include "asm_program.hpp"
#include "check_finding.hpp"
#include <vector>

namespace zero {
// A `mov` that only negates, takes the absolute value or copies a scalar, with one arithmetic reader that could do that
// itself (report).
// Lanes a region rearranges are left alone: this GPU reads some regions another way (check_forms).
[[nodiscard]] Result<std::vector<Finding>> check_baling(const AsmProgram& program, const AsmInfo& info);
}

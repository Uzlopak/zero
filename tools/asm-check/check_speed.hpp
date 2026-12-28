#pragma once
#include "asm_info.hpp"
#include "asm_program.hpp"
#include "check_finding.hpp"
#include <vector>

namespace zero {
// Findings of level speed about a kernel as a whole.
// The .ze_info switches EU fusion off.
[[nodiscard]] Result<std::vector<Finding>> check_fusion(const AsmProgram& program, const AsmInfo& info);
// Most of a long kernel's instructions wait for everything before them.
[[nodiscard]] Result<std::vector<Finding>> check_serial(const AsmProgram& program, const AsmInfo& info);
}

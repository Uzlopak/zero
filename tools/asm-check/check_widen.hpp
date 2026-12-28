#pragma once
#include "asm_info.hpp"
#include "asm_program.hpp"
#include "check_finding.hpp"
#include <vector>

namespace zero {
// A run of the same instruction of 1, 2 or 4 lanes over neighbouring elements, which one wider instruction does. Outside loops a report only.
[[nodiscard]] Result<std::vector<Finding>> check_widen(const AsmProgram& program, const AsmInfo& info);
}

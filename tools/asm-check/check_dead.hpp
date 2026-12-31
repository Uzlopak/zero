#pragma once
#include "asm_info.hpp"
#include "asm_program.hpp"
#include "check_finding.hpp"
#include <vector>

namespace zero {
// Arithmetic and loads whose result nothing needs (report): no message, jump or other effect gets it, however far it is
// passed on. A loop counter that only feeds itself counts.
[[nodiscard]] Result<std::vector<Finding>> check_dead(const AsmProgram& program, const AsmInfo& info);
}

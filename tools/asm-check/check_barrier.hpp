#pragma once
#include "asm_info.hpp"
#include "asm_program.hpp"
#include "check_finding.hpp"
#include <vector>

namespace zero {
// The barriers: one only part of the group reaches (warning), and (report) one every round, and a global load that is
// sent only after the wait.
[[nodiscard]] Result<std::vector<Finding>> check_barriers(const AsmProgram& program, const AsmInfo& info);
}

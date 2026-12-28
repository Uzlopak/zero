#pragma once
#include "asm_info.hpp"
#include "asm_program.hpp"
#include "check_finding.hpp"
#include <vector>

namespace zero {
// An atomic in a loop that answers and has no load of the same memory before it, as a lock taken blind, and a global
// atomic outside loops on one address that every thread of a group sends (report).
[[nodiscard]] Result<std::vector<Finding>> check_contention(const AsmProgram& program, const AsmInfo& info);
}

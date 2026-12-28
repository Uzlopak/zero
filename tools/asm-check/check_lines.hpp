#pragma once
#include "asm_info.hpp"
#include "asm_program.hpp"
#include "check_finding.hpp"
#include <vector>

namespace zero {
// Threads of a group that write parts of one 64-byte line of global memory, its base taken to be at a line (report).
[[nodiscard]] Result<std::vector<Finding>> check_lines(const AsmProgram& program, const AsmInfo& info);
// A block message whose address is not aligned to its elements (warning; report behind an unknown base), and one of 64
// bytes or more of global memory that starts inside a line (report).
[[nodiscard]] Result<std::vector<Finding>> check_align(const AsmProgram& program, const AsmInfo& info);
}

#pragma once
#include "asm_info.hpp"
#include "asm_program.hpp"
#include "check_finding.hpp"
#include <vector>

namespace zero {
// Plain copies of registers that only rearrange what a dpas then reads, eight or more in a file (report).
[[nodiscard]] Result<std::vector<Finding>> check_shuffle(const AsmProgram& program, const AsmInfo& info);
}

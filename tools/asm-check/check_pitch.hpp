#pragma once
#include "asm_info.hpp"
#include "asm_program.hpp"
#include "check_finding.hpp"
#include <vector>

namespace zero {
// A block message of a cache line or more whose address is stepped by a constant that is no multiple of 64 bytes, and two
// such messages a power of two of 4,096 bytes or more apart (report).
[[nodiscard]] Result<std::vector<Finding>> check_pitch(const AsmProgram& program, const AsmInfo& info);
}

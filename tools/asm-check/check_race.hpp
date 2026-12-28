#pragma once
#include "asm_info.hpp"
#include "asm_program.hpp"
#include "check_finding.hpp"
#include <vector>

namespace zero {
// Local memory that one thread of a group reads and another writes with no barrier between (warning). Only the accesses
// whose address and threads the file shows are looked at (check_affine), and none across a jump back.
[[nodiscard]] Result<std::vector<Finding>> check_race(const AsmProgram& program, const AsmInfo& info);
}

#pragma once
#include "asm_program.hpp"
#include "asm_info.hpp"
#include "check_finding.hpp"
#include <vector>

namespace zero {
// Report: straight stretches of ALU instructions whose thread waits for results while instructions that do not need them
// stand further down, so that reordering, which keeps the bits, would save clocks. One finding for loops, one for the rest.
[[nodiscard]] Result<std::vector<Finding>> check_stall(const AsmProgram& program, const AsmInfo& info);
}

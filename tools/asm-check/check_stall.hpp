#pragma once
#include "asm_program.hpp"
#include "asm_info.hpp"
#include "check_finding.hpp"
#include <vector>

namespace zero {
// Report: straight stretches of ALU instructions whose thread waits for results while instructions that do not need them
// stand further down, so that reordering, which keeps the bits, would save clocks. One finding for loops, one for the rest.
[[nodiscard]] Result<std::vector<Finding>> check_stall(const AsmProgram& program, const AsmInfo& info);

// The better order of the straight stretch holding source line `line`: its source lines in that order, without the
// `sync` lines, and the clocks as written and reordered. Waits are written anew after moving.
struct StallOrder { size_t first=0, last=0; uint32_t written=0, moved=0; std::vector<size_t> lines; };
[[nodiscard]] Result<StallOrder> stall_order(const AsmProgram& program, size_t line);
}

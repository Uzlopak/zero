#pragma once
#include "asm_program.hpp"

namespace zero {
// The instructions that can follow instruction `at`. Fused pairs and lane masks are not modelled: a jump goes to each of
// its labels, and on to the next instruction unless it is an unpredicated jmpi.
[[nodiscard]] std::vector<size_t> asm_successors(const AsmProgram& program, size_t at);
// No label and no jump between `from` and the later `to`: both run, one after the other.
[[nodiscard]] bool asm_straight(const AsmProgram& program, size_t from, size_t to);
// For each instruction, whether it can run again: whether its block lies on a cycle of the jumps.
[[nodiscard]] std::vector<bool> asm_in_loops(const AsmProgram& program);
}

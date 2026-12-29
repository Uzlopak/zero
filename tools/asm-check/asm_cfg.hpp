#pragma once
#include "asm_program.hpp"
#include <map>
#include <set>

namespace zero {
// Where instruction `at` goes when it jumps: its labels. Empty for anything but a jump.
[[nodiscard]] std::vector<size_t> asm_targets(const AsmProgram& program, size_t at);
// The instructions that can follow instruction `at`. Fused pairs and lane masks are not modelled: a jump goes to each of
// its labels, and on to the next instruction unless it is an unpredicated jmpi. A join that a thread cannot reach without
// a lane only goes on.
[[nodiscard]] std::vector<size_t> asm_successors(const AsmProgram& program, size_t at);
// The same for one lane: a goto takes it to its second label or on to the next instruction, and a join does nothing to it.
// Where no lane goes, the thread does not run, so this tells what a thread of alike lanes reaches.
[[nodiscard]] std::vector<size_t> asm_lane_successors(const AsmProgram& program, size_t at);
using AsmSuccessors=std::vector<size_t>(*)(const AsmProgram& program, size_t at);
// No label and no jump between `from` and the later `to`: both run, one after the other.
[[nodiscard]] bool asm_straight(const AsmProgram& program, size_t from, size_t to);
// The branches each of the `reached` instructions is control dependent on: those that decide whether it runs.
[[nodiscard]] std::map<size_t,std::set<size_t>> asm_control_dependence(const AsmProgram& program,
    const std::vector<size_t>& reached, AsmSuccessors successors=asm_successors);
// A natural loop: what reaches a backward jump without passing the place it goes to, and the jumps back.
struct AsmLoop { std::set<size_t> body, latches; };
// By header. A backward jump into the middle of what reaches it makes none.
[[nodiscard]] std::map<size_t,AsmLoop> asm_loops(const AsmProgram& program);
// For each instruction, whether it can run again: whether its block lies on a cycle of the jumps.
[[nodiscard]] std::vector<bool> asm_in_loops(const AsmProgram& program);
}

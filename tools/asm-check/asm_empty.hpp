#pragma once
#include "asm_program.hpp"

namespace zero {
// For each instruction, whether a thread can get there with no lane enabled. Only then does a join jump; otherwise the
// thread runs on behind it. A thread starts with lanes and keeps one on every way but a jump that leaves none.
[[nodiscard]] std::vector<bool> asm_may_arrive_empty(const AsmProgram& program);
}

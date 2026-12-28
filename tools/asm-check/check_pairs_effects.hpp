#pragma once
#include "check_pairs_values.hpp"

namespace zero {
// One write of an instruction: the units it touches, those it overwrites completely, those it reads, and whether the
// result depends on the thread number by itself. The predicate is not among the reads.
struct Effect { std::vector<uint32_t> touched, full, reads; bool by_itself=false; };
[[nodiscard]] Result<std::vector<Effect>> thread_effects(const AsmInstruction& in);
// Applies one instruction: bit by bit where thread_values follows it, else every touched unit of a write differs when
// something it reads does.
void thread_step(const AsmInstruction& in, const std::vector<Effect>& effects, ThreadUnits& state);
}

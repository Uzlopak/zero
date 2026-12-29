#pragma once
#include "check_pairs_values.hpp"

namespace zero {
// An operand through a0: its word, and the bytes past the address it holds that the operand can touch.
struct Through { uint32_t word; int32_t first, end; };
// One write of an instruction: the units it touches, those it overwrites completely, those it reads, and whether the
// result depends on the thread number by itself. The predicate is not among the reads. `from` are the sources read
// through a0, their address words among the reads; `stores` marks a write through a0, whose registers are not followed.
struct Effect { std::vector<uint32_t> touched, full, reads; bool by_itself=false; std::vector<Through> from{}; bool stores=false; };
[[nodiscard]] Result<std::vector<Effect>> thread_effects(const AsmInstruction& in);
// Whether a source read through a0 differs for another reason than its address: a register it can reach does, or a
// differing value or address was written through a0 before.
[[nodiscard]] bool differs_through(const Effect& effect, const ThreadUnits& state);
// Applies one instruction: bit by bit where thread_values follows it, else every touched unit of a write differs when
// something it reads does.
void thread_step(const AsmInstruction& in, const std::vector<Effect>& effects, ThreadUnits& state);
}

#pragma once
#include "asm_info.hpp"
#include "check_pairs_values.hpp"

namespace zero {
// The state a thread starts in. The thread number is the low byte of r0.2, below the group's thread count, and a pair's
// two differ in its lowest bit. With an odd number of threads a group (or one the host picks) a pair spans two groups, so
// nothing is known and the group ids r0.1, r0.6 and r0.7 differ too. A kernel that takes local ids loads them itself
// (see pair_loaded_ids) and finds inline data, the arguments, in r1 before that. One without that load gets the ids
// from the hardware in r1..r3, x, y and z, a word a lane: at SIMD8 the lanes of thread t are items 8t..8t+7 in x-first
// order.
[[nodiscard]] ThreadUnits pair_entry(const AsmProgram& program, const AsmInfo& info);
// After a `send.dc0` into r1..r3 from an address that holds the thread number, the per-thread data of a kernel with
// local ids: those registers hold the ids. Changes nothing for every other instruction.
void pair_loaded_ids(const AsmInstruction& in, const AsmInfo& info, ThreadUnits& state);
}

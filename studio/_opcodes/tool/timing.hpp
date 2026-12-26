// The instruction timings of the kernel opcodes_timing: each thread times loops of one instruction on its timestamp
// register tm0 and writes the clocks of every loop.
#pragma once
#include "core/status.hpp"
#include <cstdint>
#include <span>
#include <string_view>

namespace zero::opcodes {
inline constexpr size_t kTimedOps=16;
// Slot 0: the empty loop; 1..16: independent instructions (throughput); 17..32: each waits for the one before (latency).
inline constexpr size_t kSlots=1+2*kTimedOps, kThreadWords=64;
// What the kernel's loops run: turns, and instructions a turn; the variant wide runs twice as many.
inline constexpr uint32_t kIterations=16384, kPerIteration=8;

// The names of the timed instructions, in the kernel's order.
[[nodiscard]] std::span<const std::string_view> timed_ops();

// Clocks of one instruction in `slot`, from kThreadWords words a thread of both kernels: what the slowest thread's loop
// takes longer with twice the instructions, so the loop itself falls out, over the `sharing` threads that ran on one EU.
// Under load this is an upper bound: threads that finish early leave the EU less busy.
[[nodiscard]] Result<double> clocks(std::span<const uint32_t> narrow, std::span<const uint32_t> wide, size_t slot,
                                    uint32_t sharing);
}

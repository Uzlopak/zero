#pragma once
#include "ze/asm_line.hpp"

namespace zero {
// A register use that no wait covers. Lines count from 1; `distance` is in instructions.
struct MissingWait { size_t line, earlier; uint32_t distance; std::string_view hazard; };
// Every use of a register within 11 instructions of one that writes it (or, across units, reads it) that no `X@n` wait covers.
// Eight instructions apart has gone wrong once in 10,000 runs (dense_q5k_gdn_verify); Intel's compiler also covers 11 and no more.
// Not seen: anything across labels and jumps, the registers of messages and dpas, flags, accumulators, and `$n` tokens.
[[nodiscard]] Result<std::vector<MissingWait>> find_missing_waits(std::string_view assembly);
}

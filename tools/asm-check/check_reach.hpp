#pragma once
#include "asm_info.hpp"
#include "asm_program.hpp"
#include "check_affine.hpp"
#include "core/status.hpp"
#include <optional>
#include <vector>

namespace zero {
// For each instruction the threads of a group that run it, the first time the code gets there: all, or those that its
// predicate and the jumps over it let through, as far as the compared values tell. A compare of what all threads have
// alike counts as all. Nothing where who gets there cannot be told.
[[nodiscard]] Result<std::vector<std::optional<std::vector<bool>>>> asm_threads_at(const AsmProgram& program,
    const AsmInfo& info, const AffineFacts& facts);
// For each instruction a jump that lets only part of the group get there.
[[nodiscard]] Result<std::vector<std::optional<size_t>>> asm_split_by(const AsmProgram& program, const AsmInfo& info);
}

#pragma once
#include "asm_info.hpp"
#include "asm_program.hpp"
#include "core/status.hpp"
#include <optional>

namespace zero {
// The `(1|M0) cmp` with an immediate that set the flag guarding instruction `at`, on the straight way before it.
[[nodiscard]] std::optional<size_t> asm_guard(const AsmProgram& program, size_t at);
// By how much `value`, read by instruction `at`, grows from one thread of a group to the next: 1 for the thread number
// (`r0.2 & 0xFF`), the SIMD width for lane 0's local id along x in a group along x alone, and the copies of both. 0 for
// anything that only may differ between threads.
[[nodiscard]] Result<uint32_t> asm_thread_step(const AsmProgram& program, const AsmInfo& info, size_t at,
    const AsmOperand& value);
// Whether the kernel loads its local ids itself: it takes the thread number out of r127.
[[nodiscard]] bool asm_loads_ids(const AsmProgram& program);
// The threads of a group, 0 where the host picks its size.
[[nodiscard]] uint32_t asm_group_threads(const AsmInfo& info);
}

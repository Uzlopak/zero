#pragma once
#include "asm_info.hpp"
#include "asm_program.hpp"
#include "check_finding.hpp"

namespace zero {
// An integer instruction that changes a0.n must wait for the float instructions before it that use r[a0.n]: the two run in
// different units, and the pointer can move before the access has read it. attn_full_prefill_nvfp4 lost a score that way,
// once in some hundred prompts. The scan runs in file order, across labels and jumps.
[[nodiscard]] Result<std::vector<Finding>> check_pointer(const AsmProgram& program, const AsmInfo& info);
}

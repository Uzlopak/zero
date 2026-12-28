#pragma once
#include "asm_info.hpp"
#include "asm_program.hpp"
#include "check_finding.hpp"

namespace zero {
// Instruction forms that assemble but hang, reset the GPU or compute something else (tune-kernel skill,
// studio/_opcodes/README.md), and one that is right only when it is meant: `(16|M0)` without `(W)` in a SIMD8 kernel.
[[nodiscard]] Result<std::vector<Finding>> check_forms(const AsmProgram& program, const AsmInfo& info);
}

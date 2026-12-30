#pragma once
#include "asm_info.hpp"
#include "asm_program.hpp"
#include "check_finding.hpp"
#include <vector>

namespace zero {
// Reports about loops and branches: places to look at, often right as they are.
// A loop of one block with so little in it that the counting and the jump weigh.
[[nodiscard]] Result<std::vector<Finding>> check_unroll(const AsmProgram& program, const AsmInfo& info);
// A predicated global or SLM message in a loop: padded buffers need no edge test. A load whose result nothing reads is a
// prefetch, kept inside its buffer by its predicate, and is not one.
[[nodiscard]] Result<std::vector<Finding>> check_edges(const AsmProgram& program, const AsmInfo& info);
// A `goto` or `if` on a flag that may differ between lanes (asm_uniform.hpp): lanes that differ run both paths.
[[nodiscard]] Result<std::vector<Finding>> check_diverge(const AsmProgram& program, const AsmInfo& info);
// A global address that moves by a large power of two every round.
[[nodiscard]] Result<std::vector<Finding>> check_stride(const AsmProgram& program, const AsmInfo& info);
}

#pragma once
#include "asm_info.hpp"
#include "asm_program.hpp"
#include "check_finding.hpp"
#include <vector>

namespace zero {
// Findings about the messages of a straight stretch of code, their addresses followed by constant offsets.
// Two that move neighbouring pieces to or from neighbouring registers: one longer message does both.
[[nodiscard]] Result<std::vector<Finding>> check_merge(const AsmProgram& program, const AsmInfo& info);
// A load of what this thread has just stored, the same lanes at the same addresses.
[[nodiscard]] Result<std::vector<Finding>> check_reload(const AsmProgram& program, const AsmInfo& info);
// A prefetch used too soon or after a fence, and two of one cache line.
[[nodiscard]] Result<std::vector<Finding>> check_prefetch(const AsmProgram& program, const AsmInfo& info);
}

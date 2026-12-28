#pragma once
#include "asm_info.hpp"
#include "asm_program.hpp"
#include "check_finding.hpp"
#include <vector>

namespace zero {
// Findings about instructions that do what fewer or cheaper ones could.
// A jump over a few instructions that could carry the predicate themselves.
[[nodiscard]] Result<std::vector<Finding>> check_jumps(const AsmProgram& program, const AsmInfo& info);
// Two logic instructions in a row that one `bfn` does.
[[nodiscard]] Result<std::vector<Finding>> check_bfn(const AsmProgram& program, const AsmInfo& info);
// Extended math in a loop that gives the same result every round.
[[nodiscard]] Result<std::vector<Finding>> check_math(const AsmProgram& program, const AsmInfo& info);
// Many instructions in a row under one predicate, with no jump over them (report).
[[nodiscard]] Result<std::vector<Finding>> check_skip(const AsmProgram& program, const AsmInfo& info);
// Indirect register access in a loop (report).
[[nodiscard]] Result<std::vector<Finding>> check_indirect(const AsmProgram& program, const AsmInfo& info);
}

#pragma once
#include "asm_info.hpp"
#include "asm_program.hpp"
#include "check_finding.hpp"

namespace zero {
// The rules to run: all, or those named. `report` also shows the findings of level report.
struct Selection { std::vector<std::string_view> only; bool report=false; };
[[nodiscard]] bool asm_rule(std::string_view name);
// The findings of one file in line order, the marks applied: a mark gives its reason to the findings of its rule on its
// line, unless they are errors, and a mark of a rule that ran without a finding there is an error itself.
[[nodiscard]] Result<std::vector<Finding>> check_asm(const AsmProgram& program, const AsmInfo& info, const Selection& selection);
// Only an error fails a check.
[[nodiscard]] inline bool asm_fails(const Finding& f) {
  return f.level==AsmLevel::error;
}
}

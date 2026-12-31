#pragma once
#include "asm_info.hpp"
#include "asm_program.hpp"
#include "check_finding.hpp"
#include <vector>

namespace zero {
// Two integer `add`s where only the second reads the first's sum (report): one `add3` does both, or one `add` where
// both add a constant. Within a straight stretch, without a predicate flag, condition or saturation.
[[nodiscard]] Result<std::vector<Finding>> check_add3(const AsmProgram& program, const AsmInfo& info);
}

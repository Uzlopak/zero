#pragma once
#include "asm_info.hpp"
#include "asm_program.hpp"
#include "check_finding.hpp"
#include <vector>

namespace zero {
// An innermost loop that waits every turn for the loads of global memory it sent in that turn, although the next turn's
// could be on their way: their addresses come from no load, and registers and tokens are free for them. One finding of
// level speed a loop. How often the loop turns and whether other threads fill the wait is not known here.
[[nodiscard]] Result<std::vector<Finding>> check_ahead(const AsmProgram& program, const AsmInfo& info);
}

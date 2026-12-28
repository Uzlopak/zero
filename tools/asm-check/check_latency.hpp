#pragma once
#include "asm_info.hpp"
#include "asm_program.hpp"
#include "check_finding.hpp"
#include <vector>

namespace zero {
// Loads of global memory in a loop that the thread waits for before it has had anything else to do, one finding of level
// speed for each wait. Such a loop pays a round trip a turn, unless other threads fill the time, as at the memory limit.
// As reports: one line a kernel for loads from local memory waited for soon, and what check_latency_order.hpp finds.
[[nodiscard]] Result<std::vector<Finding>> check_latency(const AsmProgram& program, const AsmInfo& info);
}

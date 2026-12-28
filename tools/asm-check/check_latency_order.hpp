#pragma once
#include "asm_program.hpp"
#include "check_finding.hpp"
#include <vector>

namespace zero {
// Global loads outside loops that are asked for only once an earlier one is here, though their address does not come
// from it, so that both could have been sent first (rule `latency`, level report).
[[nodiscard]] Result<std::vector<Finding>> check_load_order(const AsmProgram& program);
}

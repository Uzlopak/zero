#pragma once
#include "asm_info.hpp"
#include "asm_program.hpp"
#include "check_finding.hpp"
#include <vector>

namespace zero {
// Findings about where the lanes of one message point.
// A gather or scatter whose lanes take neighbouring elements, and (report) a lane to a cache line.
[[nodiscard]] Result<std::vector<Finding>> check_lanes(const AsmProgram& program, const AsmInfo& info);
// SLM lanes on different addresses of the same of the 16 banks.
[[nodiscard]] Result<std::vector<Finding>> check_slm_banks(const AsmProgram& program, const AsmInfo& info);
// Global atomics of all lanes on one address, and compare-exchange in a loop.
[[nodiscard]] Result<std::vector<Finding>> check_atomics(const AsmProgram& program, const AsmInfo& info);
}

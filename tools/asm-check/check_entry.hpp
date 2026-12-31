#pragma once
#include "asm_info.hpp"
#include "asm_program.hpp"
#include "check_finding.hpp"
#include <vector>

namespace zero {
// The second entry of a kernel with local IDs (offset_to_skip_per_thread_data_load): at a multiple of 64 bytes and at an
// instruction (error), and no later than the code of the first entry needs (speed).
[[nodiscard]] Result<std::vector<Finding>> check_entry(const AsmProgram& program, const AsmInfo& info);
}

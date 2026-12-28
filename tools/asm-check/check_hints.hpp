#pragma once
#include "asm_info.hpp"
#include "asm_program.hpp"
#include "check_finding.hpp"
#include <vector>

namespace zero {
// Reports about a kernel as a whole: things to try that only a measurement can decide. One finding a kernel.
// Global messages in loops with the default cache setting.
[[nodiscard]] Result<std::vector<Finding>> check_cache(const AsmProgram& program, const AsmInfo& info);
// Correctly rounded division or root (`invm`, `rsqtm`, `madm`), where `math.inv` or `math.rsqt` may do.
[[nodiscard]] Result<std::vector<Finding>> check_exact_math(const AsmProgram& program, const AsmInfo& info);
// A matrix-unit kernel with 128 registers, or a matrix product in multiply-adds without the unit.
[[nodiscard]] Result<std::vector<Finding>> check_matrix(const AsmProgram& program, const AsmInfo& info);
// A matrix-unit kernel with a grid of two dimensions: none left to take large inputs in passes.
[[nodiscard]] Result<std::vector<Finding>> check_passes(const AsmProgram& program, const AsmInfo& info);
// Fences on global memory that run every round.
[[nodiscard]] Result<std::vector<Finding>> check_fences(const AsmProgram& program, const AsmInfo& info);
// A kernel so small that starting it costs more than running it.
[[nodiscard]] Result<std::vector<Finding>> check_tiny(const AsmProgram& program, const AsmInfo& info);
}

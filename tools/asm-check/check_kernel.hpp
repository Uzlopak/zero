#pragma once
#include "asm_info.hpp"
#include "asm_program.hpp"
#include "check_finding.hpp"
#include <vector>

namespace zero {
// Findings about what the .ze_info asks for.
// 256 registers a thread of which none above r127 is used.
[[nodiscard]] Result<std::vector<Finding>> check_registers(const AsmProgram& program, const AsmInfo& info);
// Spilled registers and private memory.
[[nodiscard]] Result<std::vector<Finding>> check_spills(const AsmProgram& program, const AsmInfo& info);
// How the group fits an Xe core: too much SLM or too many threads (error), threads that do not divide its slots, and
// (report) groups of few threads, and of one thread where something in the pair it shares with another group can differ.
[[nodiscard]] Result<std::vector<Finding>> check_slots(const AsmProgram& program, const AsmInfo& info);
}

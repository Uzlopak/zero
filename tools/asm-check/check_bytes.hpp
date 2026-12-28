#pragma once
#include "asm_info.hpp"
#include "asm_program.hpp"
#include "check_finding.hpp"

namespace zero {
// A `d8u32` load defines the low byte of each dword it fills and no more. Reports a read of such a dword wider than a byte,
// but for an `and` with a mask within a byte, along the jump graph until the dword is written again. Indirect operands are
// not followed.
[[nodiscard]] Result<std::vector<Finding>> check_bytes(const AsmProgram& program, const AsmInfo& info);
}

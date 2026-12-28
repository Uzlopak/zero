#pragma once
#include "asm_info.hpp"
#include "asm_program.hpp"
#include "check_finding.hpp"

namespace zero {
// The carry of a scalar addc arrives in acc0.0 only if the sum goes to element 0 of its register, and is read right only
// into element 0 (measured on the Arc 140T). Otherwise the address is right until its buffer crosses a 4 GiB boundary.
[[nodiscard]] Result<std::vector<Finding>> check_carry(const AsmProgram& program, const AsmInfo& info);
}

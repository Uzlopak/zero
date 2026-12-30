#pragma once
#include "asm_info.hpp"
#include "asm_program.hpp"
#include "check_finding.hpp"
#include <vector>

namespace zero {
// Predicates that read a flag bit the flag's last write did not set on some way here, one bit a lane: after a `cmp (1|M0)`
// the second lane of a `(f0.0) mov (2|M0)` takes an old bit. A predicated write and a write at a channel offset keep the
// other bits. A way that never writes the flag counts for nothing: the jump that goes round a write mostly goes round
// its reads too.
[[nodiscard]] Result<std::vector<Finding>> check_flags(const AsmProgram& program, const AsmInfo& info);
}

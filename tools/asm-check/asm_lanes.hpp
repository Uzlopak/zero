#pragma once
#include "asm_info.hpp"
#include "asm_program.hpp"
#include <optional>
#include <vector>

namespace zero {
// Each lane's address of a message lies `step` bytes behind the lane before it. `scaled`: a run-time factor multiplies
// the step, so only its being zero or not is meant.
struct AsmStride { int64_t step=0; bool scaled=false; };
// For every instruction: the stride of its address payload, where it is a message and the lanes' addresses can be told
// to form a progression on every way that leads there. Follows the registers from the thread's start.
[[nodiscard]] Result<std::vector<std::optional<AsmStride>>> asm_strides(const AsmProgram& program, const AsmInfo& info);
}

#pragma once
#include "asm_program.hpp"
#include <vector>

namespace zero {
// For each instruction, whether its flag holds one value for all the lanes it runs: on every way there a `(W)` compare of
// scalars and constants set it last, for at least that many lanes. Such a jump takes its lanes one way together.
[[nodiscard]] std::vector<bool> asm_uniform_guards(const AsmProgram& program);
}

#pragma once
#include "asm_program.hpp"
#include <cstdint>
#include <vector>

namespace zero {
// The bytes of the register file one `r[a0.n,..]` operand can touch, `first` to `last`.
struct AsmA0Reach { size_t at=0; uint32_t operand=0; bool write=false; uint32_t first=0, last=0; };
// One for each indirect operand of the code that the start reaches. The bounds of a0 follow from the immediates and
// masks that build it, over every way there; what comes from the payload, a load or an unknown operation may be anything.
// Two things are taken for granted: a value that a loop steps does not wrap around its type, and no access leaves the
// register file.
[[nodiscard]] Result<std::vector<AsmA0Reach>> asm_a0_reaches(const AsmProgram& program, uint32_t grf);
}

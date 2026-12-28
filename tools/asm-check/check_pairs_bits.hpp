#pragma once
#include "asm_program.hpp"
#include <optional>
#include <vector>

namespace zero {
// One value in the two threads of a pair: the bits that may differ between them, and the bits that may be 1. An
// immediate differs in none and its ones are its value.
struct Bits { uint32_t differs=0, ones=~0u; };
[[nodiscard]] bool bits_known(std::string_view base);
// The result of `in` on one lane's sources; none when the operation is not followed.
[[nodiscard]] std::optional<Bits> bits_apply(const AsmInstruction& in, const std::vector<Bits>& sources);
[[nodiscard]] Bits bits_negated(Bits a);
// Whether `a (condition) b` may come out differently in the two threads.
[[nodiscard]] bool bits_compare_differs(std::string_view condition, Bits a, Bits b);
}

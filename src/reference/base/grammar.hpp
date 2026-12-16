#pragma once
#include "core/grammar.hpp"
#include <string_view>

namespace zero {
// Independent CPU oracle for tests; runtime constraint transitions run on the GPU.
[[nodiscard]] uint32_t grammar_advance(const ByteGrammar&, uint32_t state, std::string_view);
bool grammar_accepts(const ByteGrammar&, std::string_view);
}

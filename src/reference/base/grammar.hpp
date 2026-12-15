#pragma once
#include "core/grammar.hpp"
#include <string_view>

namespace zero {
// Independent CPU oracle for tests; runtime constraint transitions run on the GPU.
bool grammar_accepts(const ByteGrammar&, std::string_view);
}

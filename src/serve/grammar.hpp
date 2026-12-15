#pragma once
#include "core/grammar.hpp"
#include "core/status.hpp"

namespace zero::serve {
[[nodiscard]] Result<ByteGrammar> compile_grammar(std::string_view schema, bool thinking = false);
[[nodiscard]] Result<std::string> expand_grammar_schema(std::string_view schema);
}

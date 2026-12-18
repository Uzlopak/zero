#pragma once
#include "cli/schema.hpp"

namespace zero {
class Tokenizer;
[[nodiscard]] Result<ByteGrammar> compile_gbnf(std::string_view source,uint32_t depth=0,const Tokenizer* tokenizer=nullptr);
[[nodiscard]] Result<CliConstraint> load_cli_grammar(const std::string& path,uint32_t depth=0,const Tokenizer* tokenizer=nullptr);
}

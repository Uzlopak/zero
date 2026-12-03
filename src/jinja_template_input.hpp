#pragma once
#include "jinja_template_tokens.hpp"

namespace zero {
// A preorder traversal of a simdjson value. String storage is borrowed until render returns.
// The field order is shared with Node in jinja/src/request.rs.
struct JinjaNode {
  uint8_t kind;
  uint64_t number{};
  const char* text{};
  size_t size{};
};
[[nodiscard]] Status render_jinja_input(const JinjaEnvironment*, const Tokenizer&,
                                        std::span<const JinjaNode>, ChatRequest&);
}

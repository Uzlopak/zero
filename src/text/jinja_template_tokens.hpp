#pragma once
#include "text/jinja_template.hpp"

namespace zero {
struct JinjaRender {
  std::string text;
  std::vector<std::pair<size_t, size_t>> literals;
  std::vector<std::pair<size_t, size_t>> spans;
  std::vector<uint64_t> decisions;
};
[[nodiscard]] Status tokenize_jinja(const Tokenizer& tokenizer, const JinjaRender& render,
                                    ChatRequest& request);
}

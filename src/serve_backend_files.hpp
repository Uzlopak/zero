#pragma once
// What every backend loads first: the mapped GGUF, its tokenizer and its ChatML chat template.
#include "gguf.hpp"
#include "serve_api.hpp"
#include "tokenizer.hpp"

#include <memory>
#include <optional>

namespace zero::serve {
// Keeps the mapping alive for the tokenizer, template and model that borrow it.
struct Files {
  GgufFile file;
  std::optional<Tokenizer> tokenizer{};
};
// Text encoding, the model's Jinja chat template, <|im_end|> as the stop token, and the tool-call parser
// of the Qwen3.5 and Qwen4 families; `engine.context` and `engine.model` stay the caller's.
[[nodiscard]] Status configure_chatml(ServeEngine& engine, const std::shared_ptr<Files>& files);
}

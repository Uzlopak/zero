#pragma once
#include "text/tokenizer.hpp"

namespace zero {
// The model's template with reasoning effort "off": a system line says so, and
// the answer starts after an empty think block.
[[nodiscard]] inline Result<std::vector<uint32_t>> qwen4_prompt(const Tokenizer& tokenizer,
    std::string_view user, bool first, size_t images) {
  std::vector<uint32_t> ids;
  const auto special=[&](std::string_view piece)->Status {
    const auto id=tokenizer.special_id(piece);
    if (!id) return failure("tokenizer lacks "+std::string(piece));
    ids.push_back(uint32_t(*id));
    return {};
  };
  const auto text=[&](std::string_view value)->Status {
    ZERO_ASSIGN(encoded,tokenizer.encode(value));
    ids.insert(ids.end(),encoded.begin(),encoded.end());
    return {};
  };
  if (first) {
    ZERO_CHECK(special("<|im_start|>"));
    ZERO_CHECK(text("system\nReasoning effort is set to off."));
    ZERO_CHECK(special("<|im_end|>"));
    ZERO_CHECK(text("\n"));
  }
  ZERO_CHECK(special("<|im_start|>"));
  if (!images) ZERO_CHECK(text("user\n"+std::string(user)));
  else {
    ZERO_CHECK(text("user\n"));
    for (size_t i=0;i<images;++i) {
      ZERO_CHECK(special("<|vision_start|>"));
      ZERO_CHECK(special("<|image_pad|>"));
      ZERO_CHECK(special("<|vision_end|>"));
    }
    ZERO_CHECK(text(user));
  }
  ZERO_CHECK(special("<|im_end|>"));
  ZERO_CHECK(text("\n"));
  ZERO_CHECK(special("<|im_start|>"));
  ZERO_CHECK(text("assistant\n"));
  ZERO_CHECK(special("<think>"));
  ZERO_CHECK(special("</think>"));
  return ids;
}
}

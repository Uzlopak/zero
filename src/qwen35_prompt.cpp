#include "qwen35_prompt.hpp"

namespace zero {
Result<std::vector<uint32_t>> qwen35_prompt(const Tokenizer& tokenizer, std::string_view user) {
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
  ZERO_CHECK(special("<|im_start|>"));
  ZERO_CHECK(text("user\n"+std::string(user)));
  ZERO_CHECK(special("<|im_end|>"));
  ZERO_CHECK(text("\n"));
  ZERO_CHECK(special("<|im_start|>"));
  ZERO_CHECK(text("assistant\n"));
  ZERO_CHECK(special("<think>"));
  ZERO_CHECK(text("\n\n"));
  ZERO_CHECK(special("</think>"));
  ZERO_CHECK(text("\n\n"));
  return ids;
}
}

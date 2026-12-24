#include "qwen-image/prompt.hpp"
#include <string>

namespace zero::qwen_image {
Result<Prompt> encode_prompt(const Tokenizer& tokenizer, std::string_view text) {
  const auto start=tokenizer.special_id("<|im_start|>"), end=tokenizer.special_id("<|im_end|>");
  if (!start || !end) return failure("Qwen-Image: the text encoder lacks the chat tokens",ErrorCode::validation);
  Prompt prompt;
  const auto turn=[&](std::string_view body, bool closed)->Status {
    prompt.tokens.push_back(static_cast<uint32_t>(*start));
    ZERO_ASSIGN(ids,tokenizer.encode(body));
    for (const int32_t id:ids) prompt.tokens.push_back(static_cast<uint32_t>(id));
    if (!closed) return {};
    prompt.tokens.push_back(static_cast<uint32_t>(*end));
    ZERO_ASSIGN(newline,tokenizer.encode("\n"));
    for (const int32_t id:newline) prompt.tokens.push_back(static_cast<uint32_t>(id));
    return {};
  };
  ZERO_CHECK(turn("system\nComprehend and analyze the provided prompt.",true));
  prompt.drop=static_cast<uint32_t>(prompt.tokens.size());
  ZERO_CHECK(turn("user\n"+std::string(text.empty()?" ":text),true));
  ZERO_CHECK(turn("assistant\n",false));
  return prompt;
}
}

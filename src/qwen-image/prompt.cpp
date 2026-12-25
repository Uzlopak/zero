#include "qwen-image/prompt.hpp"
#include <string>

namespace zero::qwen_image {
Result<Prompt> encode_prompt(const Tokenizer& tokenizer, std::string_view text, std::span<const VisionGrid> pictures) {
  const auto start=tokenizer.special_id("<|im_start|>"), end=tokenizer.special_id("<|im_end|>");
  if (!start || !end) return failure("Qwen-Image: the text encoder lacks the chat tokens",ErrorCode::validation);
  Prompt prompt;
  const auto turn=[&](std::string_view body, bool closed, bool opened=true)->Status {
    if (opened) prompt.tokens.push_back(static_cast<uint32_t>(*start));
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
  std::string before="user\n";
  if (!pictures.empty()) {
    const auto open=tokenizer.special_id("<|vision_start|>"), pad=tokenizer.special_id("<|image_pad|>"),
               close=tokenizer.special_id("<|vision_end|>");
    if (!open || !pad || !close) return failure("Qwen-Image: the text encoder lacks the picture tokens",ErrorCode::validation);
    prompt.tokens.push_back(static_cast<uint32_t>(*start));
    for (size_t i=0;i<pictures.size();++i) {
      ZERO_ASSIGN(ids,tokenizer.encode((i?" ":"user\n")+("<image"+std::to_string(i+1)+">")));
      for (const int32_t id:ids) prompt.tokens.push_back(static_cast<uint32_t>(id));
      prompt.tokens.push_back(static_cast<uint32_t>(*open));
      prompt.pictures.push_back(static_cast<uint32_t>(prompt.tokens.size()));
      prompt.tokens.insert(prompt.tokens.end(),size_t(pictures[i].width)*pictures[i].height,static_cast<uint32_t>(*pad));
      prompt.tokens.push_back(static_cast<uint32_t>(*close));
    }
    before.clear();
  }
  ZERO_CHECK(turn(before+std::string(text.empty()?" ":text),true,pictures.empty()));
  ZERO_CHECK(turn("assistant\n",false));
  return prompt;
}
}

#pragma once
// Tokens drafted per step: --spec-draft-n-max, named as in llama.cpp.
#include "core/status.hpp"

#include <charconv>
#include <cstdint>
#include <string_view>

namespace zero {
inline constexpr uint32_t kDefaultDraftLength=3, kMaxDraftLength=7;

[[nodiscard]] inline Result<uint32_t> parse_draft_length(std::string_view text) {
  uint32_t value=0;
  const auto [end,error]=std::from_chars(text.data(),text.data()+text.size(),value);
  if (error!=std::errc{} || end!=text.data()+text.size() || !value || value>kMaxDraftLength)
    return failure("--spec-draft-n-max must be from 1 to 7");
  return value;
}

[[nodiscard]] inline Result<uint32_t> parse_draft_minimum(std::string_view text) {
  uint32_t value=0;
  const auto [end,error]=std::from_chars(text.data(),text.data()+text.size(),value);
  if (error!=std::errc{} || end!=text.data()+text.size() || value>kMaxDraftLength)
    return failure("--spec-draft-n-min must be from 0 to 7");
  return value;
}

[[nodiscard]] inline Result<float> parse_draft_probability(std::string_view text) {
  float value=0;
  const auto [end,error]=std::from_chars(text.data(),text.data()+text.size(),value);
  if (error!=std::errc{} || end!=text.data()+text.size() || !(value>=0.f && value<=1.f))
    return failure("--spec-draft-p-min must be from 0 to 1");
  return value;
}
}

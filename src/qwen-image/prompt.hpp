#pragma once
// The chat turn the text encoder reads, with reference pictures for editing.
#include "core/status.hpp"
#include "model/vision.hpp"
#include "text/tokenizer.hpp"
#include <cstdint>
#include <string_view>
#include <vector>

namespace zero::qwen_image {
struct Prompt {
  std::vector<uint32_t> tokens;
  uint32_t drop{};  // tokens of the system turn, whose hidden states the DiT does not see
  std::vector<uint32_t> pictures;  // where each picture's width * height placeholder tokens begin
};
// An empty prompt becomes a space. Control-token spellings inside `text` stay ordinary text.
[[nodiscard]] Result<Prompt> encode_prompt(const Tokenizer&, std::string_view text,
                                           std::span<const VisionGrid> pictures={});
}

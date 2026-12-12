#pragma once
// The options `zero --prompt` and `zero --conversation` share across models.
#include "core/status.hpp"

#include <string>

namespace zero {
struct ChatCliOptions {
  std::string gguf;
  std::string prompt;          // empty with chat
  bool chat=false;
  uint32_t max_tokens=256;
  uint32_t context=8192;       // chat only
  double temperature=0, top_p=0.9;  // chat defaults to temperature 0.7
  uint64_t seed=0;
};
[[nodiscard]] Result<ChatCliOptions> parse_chat_cli(int argc, const char* const* argv);
}

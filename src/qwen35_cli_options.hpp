#pragma once
// Options of `zero --prompt` and `zero --conversation` for Qwen3.5 models.
#include "qwen35_gpu.hpp"

#include <string>

namespace zero {
struct Qwen35CliOptions {
  std::string gguf;
  std::string prompt;          // empty with chat
  bool chat=false;
  uint32_t max_tokens=256;
  uint32_t context=8192;       // chat only
  double temperature=0, top_p=0.9;  // chat defaults to temperature 0.7
  uint64_t seed=0;
  std::string backend="auto";  // auto, level-zero or vulkan
  Qwen35Options gpu;
};
[[nodiscard]] Result<Qwen35CliOptions> parse_qwen35_cli(int argc, const char* const* argv);
}

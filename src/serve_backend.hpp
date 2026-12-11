#pragma once
#include "serve_api.hpp"

#include <optional>
#include <string>
#include <vector>

namespace zero::serve {
struct BackendOptions {
  std::string gguf;
  uint32_t context = 0;  // 0: the architecture's default
  bool exact = false;    // Qwen3.5: FP32 prompt inputs instead of int8
  bool draft = false;    // Qwen3.5: draft block
  std::optional<uint32_t> draft_length;  // tokens per draft step
  uint32_t draft_min = 0;
  float draft_p_min = 0;
  std::string backend = "auto";  // Qwen3.5: auto, level-zero or vulkan
  // Qwen4: --ple, --model-draft, --spec-type, --spec-ngram-size-n, -ctk, -ctv, --draft and --spec-draft-n-max as the
  // Qwen4 command line takes them (qwen4_cli_options.hpp), kept as typed.
  std::vector<std::string> qwen4;
  std::string prompt_cache;  // --prompt-cache FILE: Qwen4 restores and saves its sequence state there
  bool prompt_cache_all = false;  // --prompt-cache-all: save after every reply, not only at shutdown
};
// Loads a GGUF of either supported architecture onto the GPU.
[[nodiscard]] Result<ServeEngine> load_engine(const BackendOptions&);
}

#pragma once
#include "serve/api.hpp"

#include <cstdint>
#include <string>
#include <vector>

namespace zero::serve {
struct BackendOptions {
  std::string gguf;
  uint32_t context = 0;  // 0: the architecture's default
  uint32_t parallel = 1; // independent sequences; full context capacity per sequence
  // Qwen4: --ple, --model-draft, --spec-type, --spec-ngram-size-n, -ctk, -ctv, --draft and --spec-draft-n-max as the
  // Qwen4 command line takes them (cli/options.hpp), kept as typed.
  std::vector<std::string> qwen4;
  std::string prompt_cache;  // --prompt-cache FILE: Qwen4 restores and saves its sequence state there
  bool prompt_cache_all = false;  // --prompt-cache-all: save after every reply, not only at shutdown
  bool expert_activity = false;
};
// Loads a Qwen4 GGUF onto the GPU.
[[nodiscard]] Result<ServeEngine> load_engine(const BackendOptions&);
}

#pragma once
#include "serve/serve_api.hpp"

#include <optional>
#include <string>
#include <vector>

namespace zero::serve {
struct BackendOptions {
  std::string gguf;
  uint32_t context = 0;  // 0: the architecture's default
  // Qwen4: --ple, --model-draft, --spec-type, --spec-ngram-size-n, -ctk, -ctv, --draft and --spec-draft-n-max as the
  // Qwen4 command line takes them (qwen4_cli_options.hpp), kept as typed.
  std::vector<std::string> qwen4;
  std::string prompt_cache;  // --prompt-cache FILE: Qwen4 restores and saves its sequence state there
  bool prompt_cache_all = false;  // --prompt-cache-all: save after every reply, not only at shutdown
};
// Loads a Qwen4 GGUF onto the GPU.
[[nodiscard]] Result<ServeEngine> load_engine(const BackendOptions&);
}

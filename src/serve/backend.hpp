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
  // Model flags such as --ple and --expert-cache-max-slots, kept as typed for the Qwen4 parser (cli/options.hpp).
  std::vector<std::string> qwen4;
  std::string prompt_cache;  // --prompt-cache FILE: Qwen4 restores and saves its sequence state there
  bool prompt_cache_all = false;  // --prompt-cache-all: save after every reply, not only at shutdown
  bool expert_activity = false;
  std::vector<double> synthetic_rates{};  // zero bench --generate only
  uint64_t synthetic_seed=0;
};
// Loads a Qwen4 GGUF onto the GPU.
[[nodiscard]] Result<ServeEngine> load_engine(const BackendOptions&);
}

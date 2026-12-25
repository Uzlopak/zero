#pragma once
#include "serve/api.hpp"

#include <algorithm>
#include <cstdint>
#include <string>
#include <vector>

namespace zero::serve {
// Qwen4's context without -c: room for an agent's instructions, tools and a few files. One slot holds all of it from
// the start, at 47 KB a token of FP32 KV.
inline constexpr uint32_t default_serve_context = 32768;
// -c, else the default, in both cases at most the model's context.
constexpr uint32_t serve_context(uint32_t requested, uint32_t model) {
  return std::min(model, requested ? requested : default_serve_context);
}
struct BackendOptions {
  std::string gguf;
  uint32_t context = 0;  // 0: the architecture's default (serve_context)
  uint32_t parallel = 1; // independent sequences; full context capacity per sequence
  // Model flags such as --ple and --expert-cache-max-slots, kept as typed for the Qwen4 parser (cli/options.hpp).
  std::vector<std::string> qwen4;
  std::string prompt_cache;  // --prompt-cache FILE: Qwen4 restores and saves its sequence state there
  bool prompt_cache_all = false;  // --prompt-cache-all: save after every reply, not only at shutdown
  std::vector<double> synthetic_rates{};  // zero bench --generate only
  uint64_t synthetic_seed=0;
};
// Loads a Qwen4 GGUF onto the GPU.
[[nodiscard]] Result<ServeEngine> load_engine(const BackendOptions&);
}

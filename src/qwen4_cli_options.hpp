#pragma once
// Options of `zero` on Qwen4: the Qwen3.5 ones that apply, --ple, and --draft with --spec-draft-n-max N: the
// MTP block chains N drafts (1 to 3, default 3) that the trunk verifies in one pass, greedy or sampled.
// -ctk/-ctv pick the KV cache type (kv_cache_type.hpp).
#include "kv_cache_type.hpp"
#include "qwen35_cli_options.hpp"

namespace zero {
struct Qwen4CliOptions {
  std::string engram;
  bool draft=false;
  uint32_t drafts=3;
  KvCacheType kv=KvCacheType::f32;
  std::string prompt_cache;  // --prompt-cache FILE: the prompt's sequence state, saved and restored (not with --draft)
  bool prompt_cache_ro=false, prompt_cache_all=false;  // llama.cpp's --prompt-cache-ro and --prompt-cache-all
  Qwen35CliOptions common;
};
[[nodiscard]] Result<Qwen4CliOptions> parse_qwen4_cli(int argc, const char* const* argv);
}

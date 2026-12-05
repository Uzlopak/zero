#pragma once
#include "status.hpp"
#include <cstdint>
#include <string>

namespace zero {
// Flags match `zero --dump-mermaid`, so scripts/mermaid_oa_export.sh can replay it.
struct Qwen35GraphOptions {
  std::string model, output, prompt="The capital of France is", prompt_file;
  std::string mode;  // empty: static graph; else startup, decode, prefill or draft
  uint32_t samples=5, warmup=1;
  bool exact=false, cache_counters=false;
};
[[nodiscard]] Result<Qwen35GraphOptions> parse_qwen35_graph_options(int argc, const char* const* argv);
}

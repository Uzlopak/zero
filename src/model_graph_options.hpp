#pragma once
#include "dispatch_analytics.hpp"
#include "specialization_ids.hpp"

namespace zero {
struct ModelGraphOptions {
  std::string model, destination, mode, prompt, prompt_file;
  uint32_t samples = 5, warmup = 1;
  uint32_t prefill_batch=INKLING_DEFAULT_PREFILL_BATCH;
  bool expert_prefill = false;
  bool cache_counters = false;
  AnalyticsOptions analytics;
};
[[nodiscard]] Result<ModelGraphOptions> parse_model_graph_options(int argc, char** argv);
[[nodiscard]] Result<std::string> capture_mermaid(const ModelGraphOptions&);
[[nodiscard]] Result<std::string> capture_startup_mermaid(const ModelGraphOptions&);
}

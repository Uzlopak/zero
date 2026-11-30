#pragma once
#include "dispatch_analytics.hpp"

namespace zero {
struct ModelGraphOptions {
  std::string model, destination, mode, prompt, prompt_file;
  uint32_t samples = 5, warmup = 1;
  bool expert_prefill = false;
  AnalyticsOptions analytics;
};
[[nodiscard]] Result<ModelGraphOptions> parse_model_graph_options(int argc, char** argv);
[[nodiscard]] Result<std::string> capture_mermaid(const ModelGraphOptions&);
[[nodiscard]] Result<std::string> capture_startup_mermaid(const ModelGraphOptions&);
}

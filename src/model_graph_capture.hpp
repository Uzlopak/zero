#pragma once
#include "dispatch_analytics.hpp"
#include "model_runner.hpp"

namespace zero {
struct CapturedGraph {
  DispatchGraph graph;
  GraphTimingSample sample;
};
// Copies every submission, preserving its registration IDs within its chunk.
// Buffer namespaces are local to a chunk: no cross-submission RAW is inferred.
[[nodiscard]] Result<CapturedGraph> capture_model_profile(const ModelProfile&, std::string_view workload_id,
                                                         double wall_ms, uint32_t completed_tokens);
}

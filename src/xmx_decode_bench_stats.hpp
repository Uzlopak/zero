#pragma once
#include "status.hpp"
#include <span>

namespace zero {
struct XmxBenchPair { double baseline_gpu, candidate_gpu, baseline_wall, candidate_wall; };
struct XmxBenchStats {
  double baseline_gpu=0,candidate_gpu=0,baseline_wall=0,candidate_wall=0;
  double ratio=0,q1=0,q3=0;
};
[[nodiscard]] Result<XmxBenchStats> summarize_xmx_bench(std::span<const XmxBenchPair>);
}

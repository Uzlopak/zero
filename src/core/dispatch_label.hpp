#pragma once
// The text of one dispatch's node in the --trace-graph flowchart.
#include "core/dispatch_trace.hpp"

namespace zero {
// Means per run.
struct DispatchStats {
  double ms=0, share=0, weight_bytes=0;
  double gap_ms=-1;  // idle before the start; below 0: unknown
  uint64_t runs=0;   // 0: it never ran
  double min_ms=0, max_ms=0;
  DispatchCounters counters{};  // means; ns 0: none
};
// The lines under the node's name, separated by <br/>.
std::string dispatch_label(const DispatchStats&, const DispatchLaunch&);
}

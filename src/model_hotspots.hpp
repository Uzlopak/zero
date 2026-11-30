#pragma once
#include "dispatch_graph.hpp"
#include "status.hpp"

#include <cstdint>
#include <functional>
#include <span>
#include <string>
#include <string_view>
#include <vector>

namespace zero {
class ModelRunner;
struct ModelConfig;

int run_model_hotspots_cli(int argc, char** argv);
bool run_model_hotspots_tests();

namespace hotspots {
struct Interval {
  double start_ms, duration_ms;
};
// Splits every instant between the dispatches active in it, so that the shares
// plus gap_ms equal total_ms even when unbarriered dispatches overlap.
struct Attribution {
  std::vector<double> ms;
  double gap_ms = 0, overlap_ms = 0;
};
[[nodiscard]] Result<Attribution> attribute(std::span<const Interval>, double total_ms);

// Reporting family of a recorded dispatch name; "Other" when unrecognized.
std::string_view family(std::string_view dispatch);

// Row label of a dispatch: indirect expert launches that cover only the rows
// the XMX path leaves to them are reported apart from the direct launches.
std::string row_label(const RecordedDispatch&);

// The state of one profiled submission, for the traffic model below.
struct Traffic {
  uint32_t batch = 1, position = 0, hidden = 0, window = 0, taps = 0, routes_per_token = 0;
  std::vector<bool> sliding;        // per physical block
  std::vector<uint32_t> kv_values;  // cached K (or V) values per position, per block
  // Means over the logical layers: all selected experts, those serving at least
  // two tokens, and rows handed to the direct Gate/Up kernel.
  double unique_experts_per_layer = 0, shared_experts_per_layer = 0, direct_rows_per_layer = 0;
};
// Modeled bytes a dispatch must touch: each bound tensor once, narrowed to the
// live part of embedding tables, KV caches, ShortConv rings and expert banks.
// It is not a DRAM counter. recorded is the batch's expert-weight byte count.
[[nodiscard]] Result<uint64_t> traffic_bytes(const DispatchGraph&, uint32_t dispatch, uint64_t recorded,
                                            const Traffic&);

struct Row {
  std::string name, detail;
  double ms = 0;
  uint64_t bytes = 0;
  uint32_t registers = 0;
  double dispatches = 0;
};
// Means per measured step. kernels and families are sorted slowest first.
struct Report {
  uint32_t batch = 1, steps = 0, first_position = 0, last_position = 0;
  double wall_ms = 0, gpu_ms = 0;                    // without per-dispatch timestamps
  double host_median_ms = 0, host_max_ms = 0;        // per-step wall minus GPU
  double profiled_gpu_ms = 0, gap_ms = 0, overlap_ms = 0;
  double unique_experts_per_layer = 0;
  std::vector<Row> kernels, families;
};
// step advances (or rewinds to) one measured submission of batch tokens.
// Warmup steps are discarded; profiled and unprofiled steps alternate.
[[nodiscard]] Result<Report> measure(ModelRunner&, const ModelConfig&, uint32_t batch, uint32_t steps,
                                    uint32_t warmup, const std::function<Status()>& step);
std::string render(const Report&);
}
}

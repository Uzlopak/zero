#pragma once
// The figures derived from samples, computed as the web console computes them.
#include "serve/overview.hpp"

#include <span>
#include <string_view>

namespace zero::serve {
// P50, P90 and P99 by nearest rank.
struct Percentiles {
  std::array<double, 3> values{};
  size_t samples = 0;
};
// Over the replies among the newest `range` that ended in stop or length.
struct Latency {
  Percentiles queue, first, total;
  std::array<uint64_t, TokenTiming::bounds_ms.size() + 1> bins{};
  uint64_t intervals = 0;
  size_t requests = 0;
};
struct Stalls {
  uint64_t count = 0, intervals = 0;
  size_t affected = 0;
  std::optional<double> last, longest;
};
struct Verification {
  uint64_t rounds = 0;
  double tokens = 0;              // per pass: the target token and the accepted drafts
  std::vector<uint64_t> lengths;  // passes accepting exactly 0, 1, ... drafts
};
// A row of the request list: live, queued or finished.
struct ListRow {
  std::string id, state;
  const RequestRow* done = nullptr;
  const SlotState* slot = nullptr;
  const QueueEntry* queued = nullptr;
};
[[nodiscard]] Latency latency_stats(std::span<const RequestRow>, size_t range);
[[nodiscard]] Stalls stall_stats(std::span<const RequestRow>, size_t threshold_ms, size_t range, bool successful_only = true);
[[nodiscard]] std::optional<Verification> verification(const std::vector<uint64_t>& offered, const std::vector<uint64_t>& accepted);
[[nodiscard]] std::vector<ListRow> request_list(const Overview&, std::string_view outcome, std::string_view search);
// Rates and energy-derived power need the sample `seconds` before; without it they are absent.
[[nodiscard]] Sample take_sample(const Overview& now, const Overview* before, double seconds, double time);
}

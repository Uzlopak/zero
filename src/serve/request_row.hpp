#pragma once
// One finished request as the metrics keep it: server-assigned ID and scalar measurements only.
#include <array>
#include <cstdint>
#include <optional>
#include <string>

namespace zero::serve {
// One request's server-side token emissions. Disjoint buckets keep storage
// bounded even for long responses, with no shared lock in the token callback.
struct TokenTiming {
  static constexpr std::array<int, 9> bounds_ms{1, 5, 10, 20, 40, 80, 160, 320, 1000};
  using Bins = std::array<uint32_t, bounds_ms.size() + 1>;
  Bins intervals{};
  std::optional<double> first_ms;
  std::optional<double> last_gap_ms, max_gap_ms;
  double last_ms = 0;
  void observe(double elapsed_ms);
};
struct RequestRow {
  std::string id{}, reason{};
  int64_t finished_ms = 0;
  uint32_t prompt = 0, cached = 0, generated = 0;
  double prefill = 0, decode = 0, wait_ms = 0, duration_ms = 0, queue_ms = 0;
  uint64_t drafts = 0, accepted = 0, rounds = 0;
  std::optional<float> mtp_threshold{};
  TokenTiming timing{};
};
}

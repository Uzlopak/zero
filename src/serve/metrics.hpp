#pragma once
// Prometheus text for GET /metrics: what the server did, by request.
#include "core/experts.hpp"
#include "serve/device.hpp"
#include "serve/generate.hpp"
#include "serve/overview.hpp"
#include "serve/request_row.hpp"

#include <array>
#include <cstdint>
#include <deque>
#include <map>
#include <mutex>
#include <optional>
#include <string>
#include <string_view>

namespace zero::serve {
// What a reply held, beside its Generation.
struct ReplyContents {
  uint32_t tool_calls = 0, reasoning_tokens = 0;
  std::string_view request_id{};
  double queue_ms = 0;
  TokenTiming timing{};
};

class Metrics {
 public:
  void queued();   // a request waits for the model
  void started();  // it holds the model
  void left();     // it ended without a reply to count (rejected, or the server is stopping)
  // Finish a running request with stop, length, abort or error. The wait includes all time
  // before slot acquisition, including preparation. ReplyContents records the FIFO wait separately.
  void finished(std::string_view reason, const Generation&, double wait_seconds, double total_seconds, const ReplyContents& = {});
  // Constant labels of zero_build_info (commit, kv, speculation, ...), set once.
  void set_info(std::map<std::string, std::string> labels);
  [[nodiscard]] std::string requests_json() const;
  void collect(Overview&) const;  // the request figures of the terminal overview
  [[nodiscard]] std::string render(std::string_view model, uint32_t context, const DeviceStats&,
                                   const ExpertLoadMetrics* experts=nullptr) const;

 private:
  struct Histogram {
    static constexpr std::array<double, 11> bounds{0.01, 0.05, 0.1, 0.5, 1, 2.5, 5, 10, 30, 60, 300};
    std::array<uint64_t, bounds.size()> below{};
    uint64_t count = 0;
    double sum = 0;
    void add(double value);
  };
  // Only server-assigned IDs and scalar measurements enter this bounded history.
  std::deque<RequestRow> recent_;
  mutable std::mutex mutex_;
  uint64_t running_ = 0, waiting_ = 0, prompt_tokens_ = 0, cached_tokens_ = 0, query_tokens_ = 0, generated_ = 0;
  uint64_t drafted_ = 0, accepted_ = 0;
  std::optional<float> mtp_threshold_;
  uint64_t checkpoints_ = 0, checkpoint_bytes_ = 0;  // as the last request left them
  uint64_t starts_[5]{}, snapshots_taken_ = 0, tool_calls_ = 0, reasoning_tokens_ = 0;
  std::map<std::string, std::string> info_;
  std::array<uint64_t, Speculation::positions> offered_at_{}, accepted_at_{};
  uint64_t stopped_ = 0, length_ = 0, aborted_ = 0, failed_ = 0;
  double prompt_seconds_ = 0, decode_seconds_ = 0, prefill_rate_ = 0, decode_rate_ = 0;
  Histogram first_token_, duration_, per_token_, queue_wait_;
  std::array<uint64_t, TokenTiming::bounds_ms.size()> intervals_below_{};
  uint64_t intervals_count_ = 0;
  double intervals_seconds_ = 0;
};
}

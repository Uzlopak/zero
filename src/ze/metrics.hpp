#pragma once
// Hardware counters (Level Zero's ComputeBasic group), queried around single dispatches of a profiled run.
// ZET_ENABLE_METRICS=1 turns them on, and needs a Metrics Library that can make queries for the GPU.
#include "core/dispatch_trace.hpp"
#include <level_zero/zet_api.h>

#include <memory>
#include <string>
#include <vector>

namespace zero {
struct ZeMetricScratch {
  std::vector<uint8_t> raw;
  std::vector<zet_typed_value_t> values;
};

class ZeMetrics {
 public:
  // Activates the group on the context; the failure says why there are no counters.
  [[nodiscard]] static Result<std::unique_ptr<ZeMetrics>> create(ze_context_handle_t, ze_device_handle_t);
  ~ZeMetrics();
  ZeMetrics(const ZeMetrics&) = delete;
  ZeMetrics& operator=(const ZeMetrics&) = delete;
  [[nodiscard]] Result<zet_metric_query_pool_handle_t> pool(uint32_t queries) const;
  // The counters of a completed query. Each independent reader owns its reusable scratch.
  [[nodiscard]] Result<DispatchCounters> read(zet_metric_query_handle_t, ZeMetricScratch&) const;

 private:
  ZeMetrics() = default;
  ze_context_handle_t context_{};
  ze_device_handle_t device_{};
  zet_metric_group_handle_t group_{};
  double gti_scale_=1;
  std::vector<std::string> names_;  // the group's metrics, in the order of its values
};

// One batch's queries, made as dispatches are added.
class ZeQueries {
 public:
  ZeQueries() = default;
  ~ZeQueries();
  ZeQueries(const ZeQueries&) = delete;
  ZeQueries& operator=(const ZeQueries&) = delete;
  [[nodiscard]] Result<zet_metric_query_handle_t> make(const ZeMetrics&);
  [[nodiscard]] Status reset() const;

 private:
  static constexpr uint32_t kBlock=64;
  std::vector<zet_metric_query_pool_handle_t> pools_;
  std::vector<zet_metric_query_handle_t> queries_;
};
}

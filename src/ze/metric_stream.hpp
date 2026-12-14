#pragma once
// Continuous device-wide OA sampling. No events or queries are appended to application command lists.
// Requires ZET_ENABLE_METRICS=1 before Level Zero initialization. The capture is diagnostic, not timing-free.
#include "core/status.hpp"
#include <cstdint>
#include <memory>
#include <ostream>
namespace zero {
class ZeMetricStream {
 public:
  [[nodiscard]] static Result<std::unique_ptr<ZeMetricStream>> create(uint32_t period_ns);
  ~ZeMetricStream();
  ZeMetricStream(const ZeMetricStream&)=delete;
  ZeMetricStream& operator=(const ZeMetricStream&)=delete;
  [[nodiscard]] Status start();
  // Completes collection and writes raw metric values plus host/device clock boundaries, outside timing.
  [[nodiscard]] Status finish(std::ostream&);
 private:
  ZeMetricStream();
  struct State;
  std::unique_ptr<State> state_;
};
}

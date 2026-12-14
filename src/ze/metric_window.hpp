#pragma once
#include "core/status.hpp"
namespace zero {
// Arc 140T OA clock: 32 bits at 38.4 MHz. Values returned by the metrics API are nanoseconds in that epoch.
inline constexpr double kArcMetricPeriodNs=4294967296.0/38400000.0*1e9;
struct MetricWindow {
  double start_ns,end_ns;
  double read_bytes=0,write_bytes=0,sample_ns=0;
  double previous_ns=0;
  bool seen=false;
  // Clip each periodic report to the measured host/device boundary, including partial boundary reports.
  [[nodiscard]] Status add(double at_ns,double duration_ns,double read,double write);
};
}

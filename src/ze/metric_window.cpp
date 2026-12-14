#include "ze/metric_window.hpp"
#include <algorithm>
#include <cmath>
namespace zero {
Status MetricWindow::add(double at,double duration,double read,double write){
  if(!std::isfinite(at) || !std::isfinite(duration) || !std::isfinite(read) || !std::isfinite(write) ||
      duration<0 || read<0 || write<0 || !(end_ns>start_ns))return failure("invalid metric report or capture window");
  if(!duration)return {};
  const double anchor=seen?previous_ns:start_ns;
  at+=std::round((anchor-at)/kArcMetricPeriodNs)*kArcMetricPeriodNs;
  previous_ns=at;seen=true;
  const double overlap=std::max(0.0,std::min(at+duration,end_ns)-std::max(at,start_ns));
  sample_ns+=overlap;read_bytes+=read*overlap/duration;write_bytes+=write*overlap/duration;
  return {};
}
}

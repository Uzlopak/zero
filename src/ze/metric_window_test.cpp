#include "ze/metric_window.hpp"
#include "core/test_support.hpp"
#include <cmath>
using namespace zero;
int main(){
  constexpr double p=kArcMetricPeriodNs;
  MetricWindow window{p-100,p+100};
  test_ok(window.add(p-150,100,1000,100));
  test_ok(window.add(p-50,100,2000,200));
  test_ok(window.add(0,0,999,999)); // context-switch reports with no duration must not advance the clock
  test_ok(window.add(50,100,3000,300));
  test_require(std::abs(window.read_bytes-4000)<.01 && std::abs(window.write_bytes-400)<.01 &&
      std::abs(window.sample_ns-200)<.01,"window clipping or OA rollover lost traffic");
  test_require(!window.add(150,-1,1,1),"accepted negative duration");
  MetricWindow gap{10,110};test_ok(gap.add(20,50,100,10));
  test_require(gap.sample_ns==50 && gap.read_bytes==100,"idle gap counted as sampled time");
}

// Readout scratch belongs to the caller, so independent batches need no shared mutable buffers.
#include "ze/metrics_test_fixture.hpp"
#include "core/test_support.hpp"
using namespace zero;
using namespace zero::metric_test;
namespace { bool track=false;size_t allocations=0; }
extern "C" void* __real__Znwm(size_t);
extern "C" void* __wrap__Znwm(size_t size){if(track)++allocations;return __real__Znwm(size);}
int main(){
  auto metrics=test_value(ZeMetrics::create(context(),device()));
  ZeMetricScratch scratch;
  const auto counters=test_value(metrics->read(query(),scratch));
  test_require(counters.ns==10 && counters.read_bytes==80 && counters.write_bytes==120 && counters.active==40,
               "Arc 140T calibration and metric mapping");
  track=true;
  const auto reused=metrics->read(query(),scratch);
  track=false;
  test_require(reused && allocations==0,"readout reuses raw and typed storage");
  driver.raw_bytes=32;
  test_value(metrics->read(query(),scratch));
  allocations=0;track=true;
  const auto grown=metrics->read(query(),scratch);
  track=false;
  test_require(grown && allocations==0,"larger reports retain reusable storage");
  ZeMetricScratch separate;
  test_value(metrics->read(query(),separate));
  test_require(separate.raw.data()!=scratch.raw.data(),"independent reader storage");
  driver.fail_read=true;
  test_require(!metrics->read(query(),scratch),"raw read error propagated");
  driver.fail_calculate=true;
  test_require(!metrics->read(query(),scratch),"calculation error propagated");
  test_value(metrics->read(query(),scratch));
  for(uint32_t count:{0u,3u,5u}){
    driver.value_count=count;
    test_require(!metrics->read(query(),scratch),"incomplete or multiple metric rows rejected");
  }
  driver.value_count=4;driver.raw_bytes=0;
  test_require(!metrics->read(query(),scratch),"empty raw report rejected");
  driver.raw_bytes=16;
  metrics.reset();
  driver.device=0x56a0;
  metrics=test_value(ZeMetrics::create(context(),device()));
  test_require(test_value(metrics->read(query(),scratch)).read_bytes==20,"other GPU keeps driver scale");
  metrics.reset();
  driver.device=0x7d51;driver.vendor=0x1234;
  metrics=test_value(ZeMetrics::create(context(),device()));
  test_require(test_value(metrics->read(query(),scratch)).write_bytes==30,"PCI ID correction also checks vendor");
}

// Exercise production ownership and domain selection without a Metrics Library or GPU.
#include "ze/metrics_test_fixture.hpp"
#include "ze/metric_group.hpp"
#include "core/test_support.hpp"
#include <algorithm>
using namespace zero;
using namespace zero::metric_test;
int main(){
  {
    auto metrics=test_value(ZeMetrics::create(context(),device()));
    test_require(driver.active==reinterpret_cast<zet_metric_group_handle_t>(uintptr_t(2)),
                 "lowest matching domain, including combined sampling flags");
    test_require(driver.pools==0,"probe pool released");
  }
  test_require(driver.deactivated==1,"group deactivated");
  test_require(test_value(ze_metric_group(device(),ZET_METRIC_GROUP_SAMPLING_TYPE_FLAG_TIME_BASED))==
      reinterpret_cast<zet_metric_group_handle_t>(uintptr_t(2)),"time-based group uses the same domain policy");
  std::swap(driver.groups[0],driver.groups[1]);
  {
    auto metrics=test_value(ZeMetrics::create(context(),device()));
    test_require(!metrics->pool(0),"empty query pool rejected");
    test_require(driver.active==reinterpret_cast<zet_metric_group_handle_t>(uintptr_t(1)),"domain choice independent of enumeration order");
    {
      ZeQueries queries;
      driver.fail_query=true;
      test_require(!queries.make(*metrics),"first query failure propagated");
      test_require(driver.pools==0,"new pool rolled back after first query failure");
      test_value(queries.make(*metrics));
      test_require(driver.last_index==0 && driver.pools==1,"retry starts at slot zero");
      driver.fail_query=true;
      test_require(!queries.make(*metrics) && driver.pools==1,"failed existing-pool query keeps live pool");
      test_value(queries.make(*metrics));
      test_require(driver.last_index==1,"existing-pool retry reuses failed slot");
      for(uint32_t i=2;i<64;++i)test_value(queries.make(*metrics));
      driver.fail_pool=true;
      test_require(!queries.make(*metrics) && driver.pools==1,"pool creation failure preserves first page");
      driver.fail_query=true;
      test_require(!queries.make(*metrics) && driver.pools==1,"new page query failure rolls page back");
      test_value(queries.make(*metrics));
      test_require(driver.last_index==0 && driver.pools==2,"next page starts at slot zero");
      test_ok(queries.reset());
      test_require(driver.resets==65,"all live queries reset");
    }
    test_require(driver.queries==0 && driver.pools==0,"queries and pools released");
  }
  driver.fail_pool=true;
  const auto failed=ZeMetrics::create(context(),device());
  test_require(!failed && !driver.active,"failed probe deactivates group");
  for(auto& group:driver.groups)group.name="Other";
  const auto missing=ZeMetrics::create(context(),device());
  test_require(!missing && missing.error().code==ErrorCode::unsupported,"missing group rejected");
}

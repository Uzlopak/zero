#include "dispatch_analytics.hpp"
#include "test_support.hpp"
#include <cmath>
#include <limits>
#include <algorithm>

int main() {
  using namespace zero;
  DispatchGraph graph;
  graph.scopes={{"cache fixture"}};
  graph.dispatches={{"consumer","copy",0,20,{1,1,1},{}},{"producer","copy",0,20,{1,1,1},{}}};
  graph.commands={{false,1},{false,0}};
  CaptureMetadata metadata;metadata.workload_id="fixed";
  auto analytics=test_value(analyze_dispatches(graph,metadata,{}));
  CacheCounter l1{1,"Load Store Cache Byte Read","L1Cache","bytes read, excluding SLM"};
  CacheCounter l3{2,"L3 Byte Read","L3Cache","bytes read from GPU L3"};
  GraphTimingSample a;a.graph_id=analytics.graph_id;a.workload_id="fixed";
  a.entries={{1},{0}};
  a.entries[0].cache_counters={{l1,100}};a.entries[1].cache_counters={{l1,10}};
  auto b=a;b.entries[0].cache_counters[0].value=300;b.entries[1].cache_counters[0].value=30;
  auto c=a;c.entries[0].cache_counters={{l3,80}};c.entries[1].cache_counters={{l3,8}};
  std::array samples{a,c,b,c};
  test_ok(attach_cache_profiles(analytics,graph,samples,2));
  test_require(analytics.cache_capture_groups==2 && analytics.cache_samples_per_group==2,"cache groups lost");
  const auto l1_mean=[&](uint32_t dispatch) {
    const auto& counters=analytics.dispatches[dispatch].cache_counters;
    const auto it=std::ranges::find_if(counters,[&](const auto& value){return value.counter.name==l1.name;});
    test_require(it!=counters.end(),"L1 series missing");return it->bytes.mean;
  };
  test_require(l1_mean(0)==20 && l1_mean(1)==200,"counters joined by vector position");
  auto text=test_value(graph.mermaid(std::array{0u},&analytics));
  for (const char* expected:{"GPU cache counters","VK_KHR_performance_query","L2 counters unavailable",
      "Load Store Cache Byte Read","L3 Byte Read","separate from timing samples","CPU cache counters unavailable"})
    test_require(text.find(expected)!=text.npos,std::string("cache legend missing: ")+expected);
  test_require(text.find("hit_rate")==text.npos,"byte counters fabricated hit rates");
  auto reject=[&](auto bad) {
    auto untouched=test_value(analyze_dispatches(graph,metadata,{}));
    test_require(!attach_cache_profiles(untouched,graph,bad,2),"invalid cache capture accepted");
    test_require(untouched.dispatches[0].cache_counters.empty(),"failed attachment published partial counters");
  };
  auto bad=samples;++bad[0].graph_id;reject(bad);
  bad=samples;bad[0].workload_id="other";reject(bad);
  bad=samples;bad[0].entries[0].dispatch=0;reject(bad);
  bad=samples;bad[0].entries.pop_back();reject(bad);
  bad=samples;bad[0].entries[0].cache_counters.clear();reject(bad);
  bad=samples;bad[0].entries[0].cache_counters.push_back({l1,1});reject(bad);
  for (auto number:{-1.0,std::numeric_limits<double>::quiet_NaN(),std::numeric_limits<double>::infinity()}) {
    bad=samples;bad[0].entries[0].cache_counters[0].value=number;reject(bad);
  }
  bad=samples;bad[0].entries[0].cache_counters[0].counter.description="different semantics";reject(bad);
  reject(std::span(samples).first(3));
  std::cout << "PASS cache aggregation, identity, coverage, invalid values and labels\n";
}

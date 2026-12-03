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
  // Four representative valid values plus the exact published D642 P95. The
  // historic four raw values were not archived, so this is not a reconstruction.
  std::vector<GraphTimingSample> regression(5,c);
  for (auto& sample:regression) {
    sample.entries[0].cache_counters[0].value=500040448;
    sample.entries[0].cache_counters.push_back({l1,42});
    sample.entries[1].cache_counters[0].value=123;
    sample.entries[1].cache_counters.push_back({l1,7});
  }
  VkPerformanceCounterResultKHR raw{};raw.uint64=18446743799330926592ull;
  regression[4].entries[0].cache_counters[0]=test_value(decode_cache_counter(l3,raw));
  auto filtered=analytics;
  filtered.wall_ms.samples=5;filtered.wall_ms.mean=7;
  filtered.dispatches[1].timing.us.mean=12;
  test_ok(attach_cache_profiles(filtered,graph,regression,5));
  const auto& retained=filtered.dispatches[1].cache_counters[0];
  test_require(retained.bytes.samples==4 && retained.bytes.mean==500040448 && retained.bytes.p95==500040448,
      "D642 wrap-range sample contaminated retained statistics");
  test_require(retained.rejected.size()==1 && retained.rejected[0].sample==5 &&
      retained.rejected[0].value.raw->uint64==raw.uint64,"rejected raw result or ordinal lost");
  test_require(filtered.dispatches[0].cache_counters[0].bytes.samples==5 &&
      filtered.dispatches[0].cache_counters[0].bytes.mean==123,"valid neighboring dispatch discarded");
  test_require(filtered.dispatches[1].cache_counters[1].bytes.samples==5 &&
      filtered.dispatches[1].cache_counters[1].bytes.mean==42,"valid neighboring counter discarded");
  test_require(filtered.wall_ms.samples==5 && filtered.wall_ms.mean==7 && filtered.dispatches[1].timing.us.mean==12,
      "cache quarantine altered the timing trace");
  text=test_value(graph.mermaid(std::array{0u},&filtered));
  for(auto label:{"rejected=1","raw=18446743799330926592","storage=UINT64","sample=5","unsigned-wrap",
      "cache_rejected_0","D1 rejected hardware byte measurements"})
    test_require(text.find(label)!=text.npos,"rejected measurement was not disclosed");
  for(auto& sample:regression) sample.entries[0].cache_counters[0]=test_value(decode_cache_counter(l3,raw));
  test_ok(attach_cache_profiles(filtered,graph,regression,5));
  text=test_value(graph.mermaid(std::array{0u},&filtered));
  test_require(text.find("bytes unavailable: valid n=0")!=text.npos &&
      filtered.dispatches[0].cache_counters[0].bytes.samples==5,"all-invalid series became zero or discarded other data");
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
    bad=samples;bad[0].entries[0].cache_counters[0].value=number;
    auto partial=analytics;test_ok(attach_cache_profiles(partial,graph,bad,2));
    auto it=std::ranges::find_if(partial.dispatches[1].cache_counters,[&](const auto& value){return value.counter.name==l1.name;});
    test_require(it!=partial.dispatches[1].cache_counters.end() && it->bytes.samples==1 &&
        it->rejected.size()==1,"invalid scalar discarded complete capture");
  }
  bad=samples;bad[0].entries[0].cache_counters[0].counter.description="different semantics";reject(bad);
  reject(std::span(samples).first(3));
  std::cout << "PASS cache aggregation, identity, coverage, invalid values and labels\n";
}

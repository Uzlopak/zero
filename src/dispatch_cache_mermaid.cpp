#include "dispatch_analytics_mermaid.hpp"
#include <iomanip>
#include <map>

namespace zero {
std::string cache_counter_label(const DispatchAnalytics& dispatch) {
  std::ostringstream out;out << std::fixed << std::setprecision(1);
  for (const auto& counter:dispatch.cache_counters) {
    out << "<br/>HW " << mermaid_escape(counter.counter.name) << " bytes: mean=" << counter.bytes.mean
        << " median=" << counter.bytes.median << " p95=" << counter.bytes.p95 << " n=" << counter.bytes.samples;
  }
  return out.str();
}
void cache_counter_header(std::ostream& out,const GraphAnalytics& analytics) {
  out << "  subgraph cache_profile[\"GPU cache counters\"]\n";
  if (!analytics.cache_samples_per_group) {
    out << "    cache_status[\"L1/L2/L3 cache counters unavailable: no hardware-counter capture"
        << "<br/>Enable --mermaid-cache-counters for decode or prefill\"]\n  end\n";
    return;
  }
  out << "    cache_status[\"VK_KHR_performance_query; command-scope hardware byte counters"
      << "<br/>" << analytics.cache_capture_groups << " single-pass groups; " << analytics.cache_samples_per_group
      << " samples/group; fixed-workload captures separate from timing samples"
      << "<br/>Counters cover the dispatch; per-SSBO cache attribution unavailable"
      << "<br/>Measured zero is retained; hit/miss rates and residency unavailable"
      << "<br/>L3 preserves the GPU driver's label; CPU cache counters unavailable\"]\n";
  std::map<std::string,CacheCounter> counters;
  for (const auto& dispatch:analytics.dispatches) for (const auto& value:dispatch.cache_counters)
    counters.emplace(value.counter.name,value.counter);
  bool l1=false,l2=false,l3=false;uint32_t index=0;
  for (const auto& [name,c]:counters) {
    l1 |= c.category.find("L1")!=std::string::npos;
    l2 |= c.category.find("L2")!=std::string::npos || name.starts_with("L2 ");
    l3 |= c.category.find("L3")!=std::string::npos || name.starts_with("L3 ");
    out << "    cache_metric" << index << "[\"" << mermaid_escape(c.category) << " / " << mermaid_escape(name)
        << "<br/>" << mermaid_escape(c.description) << "\"]\n";
    out << "    cache_status ~~~ cache_metric" << index++ << '\n';
  }
  for (auto [present,name]:{std::pair{l1,"L1"},std::pair{l2,"L2"},std::pair{l3,"L3"}}) if (!present)
    out << "    cache_missing_" << name << "[\"" << name << " counters unavailable: not exposed by driver\"]\n";
  out << "  end\n";
}
}

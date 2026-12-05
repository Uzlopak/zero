#include "dispatch_analytics_mermaid.hpp"
#include <iomanip>
#include <map>

namespace zero {
std::string cache_counter_label(const DispatchAnalytics& dispatch) {
  std::ostringstream out;out << std::fixed << std::setprecision(1);
  for (const auto& counter:dispatch.cache_counters) {
    out << "<br/>HW " << mermaid_escape(counter.counter.name);
    if (counter.bytes.samples)
      out << " bytes: mean=" << counter.bytes.mean << " median=" << counter.bytes.median
          << " p95=" << counter.bytes.p95 << " n=" << counter.bytes.samples;
    else out << " bytes unavailable: valid n=0";
    if (!counter.rejected.empty()) {
      out << " attempted=" << counter.attempted_samples << " rejected=" << counter.rejected.size();
      for (const auto& rejected:counter.rejected)
        out << "<br/>Rejected " << mermaid_escape(counter.counter.name) << " sample=" << rejected.sample << ' '
            << mermaid_escape(cache_counter_sample_label(rejected.value)) << ": "
            << mermaid_escape(cache_counter_rejection(rejected.value));
    }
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
      << "<br/>Invalid byte samples are quarantined individually; statistics use valid n; rejected raw values are retained, never corrected"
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
  // Disclosure does not depend on a dispatch being in a selected detail scope
  // or hot list. Keep the rejected sample visible alongside the cache legend.
  uint32_t rejected_index=0;
  for (size_t dispatch=0;dispatch<analytics.dispatches.size();++dispatch)
    for (const auto& counter:analytics.dispatches[dispatch].cache_counters) if (!counter.rejected.empty()) {
      DispatchAnalytics isolated;isolated.cache_counters={counter};
      const auto id=rejected_index++;
      out << "    cache_rejected_" << id << "[\"D" << dispatch
          << " rejected hardware byte measurements" << cache_counter_label(isolated) << "\"]\n"
          << "    cache_status ~~~ cache_rejected_" << id << '\n';
    }
  out << "  end\n";
}
}

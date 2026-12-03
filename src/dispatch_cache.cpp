#include "dispatch_analytics.hpp"
#include <algorithm>
#include <cmath>
#include <numeric>
#include <set>

namespace zero {
Status attach_cache_profiles(GraphAnalytics& analytics,const DispatchGraph& graph,
    std::span<const GraphTimingSample> samples,uint32_t expected) {
  ZERO_ASSIGN(identity,graph_identity(graph));
  if (!expected || samples.empty() || analytics.graph_id!=identity ||
      analytics.dispatches.size()!=graph.dispatches.size() || analytics.metadata.workload_id.empty())
    return failure("cache capture requires matching graph, workload and samples");
  std::set<uint32_t> recorded;
  for (const auto& command:graph.commands) if (!command.is_barrier) recorded.insert(command.dispatch);
  if (recorded.empty()) return failure("cache graph has no recorded dispatches");
  std::map<std::string,CacheCounter> definitions;
  std::map<std::vector<std::string>,uint32_t> groups;
  std::vector<std::map<std::string,std::vector<double>>> values(graph.dispatches.size());
  std::vector<std::map<std::string,std::vector<RejectedCacheSample>>> rejected(graph.dispatches.size());
  for (const auto& sample:samples) {
    if (sample.graph_id!=identity || sample.workload_id!=analytics.metadata.workload_id || sample.entries.size()!=recorded.size())
      return failure("cache capture graph, workload or coverage mismatch");
    std::set<uint32_t> seen;
    std::vector<std::string> schema;
    for (const auto& entry:sample.entries) {
      if (!recorded.contains(entry.dispatch) || !seen.insert(entry.dispatch).second || entry.cache_counters.empty())
        return failure("missing, duplicate or unrecorded cache dispatch");
      std::vector<std::string> names;
      for (const auto& value:entry.cache_counters) {
        const auto& c=value.counter;
        if (c.name.empty()) return failure("unnamed hardware cache counter");
        if (std::ranges::find(names,c.name)!=names.end()) return failure("duplicate hardware cache counter");
        names.push_back(c.name);
        auto [it,inserted]=definitions.emplace(c.name,c);
        if (!inserted && it->second!=c) return failure("cache counter semantics changed between samples");
        auto& numbers=values[entry.dispatch][c.name];
        auto& invalid=rejected[entry.dispatch][c.name];
        if (cache_counter_rejection(value).empty()) numbers.push_back(value.value);
        else invalid.push_back({uint32_t(numbers.size()+invalid.size()+1),value});
      }
      std::ranges::sort(names);
      if (schema.empty()) schema=names;
      else if (schema!=names) return failure("partial cache counter coverage within sample");
    }
    ++groups[schema];
  }
  std::set<std::string> covered;
  for (const auto& [schema,count]:groups) {
    if (count!=expected) return failure("incomplete cache sample group");
    for (const auto& name:schema)
      if (!covered.insert(name).second) return failure("cache counter overlaps separate sample groups");
  }
  std::vector<std::vector<CacheCounterStats>> prepared(graph.dispatches.size());
  for (auto dispatch:recorded) for (auto& [name,numbers]:values[dispatch]) {
    auto& invalid=rejected[dispatch][name];
    if (numbers.size()+invalid.size()!=expected) return failure("incomplete dispatch cache sample series");
    if (numbers.empty()) {
      prepared[dispatch].push_back({definitions.find(name)->second,{},expected,std::move(invalid)});
      continue;
    }
    std::ranges::sort(numbers);
    const auto n=numbers.size();const auto sum=std::accumulate(numbers.begin(),numbers.end(),0.0);
    if (!std::isfinite(sum)) return failure("cache counter aggregate overflow");
    const TimingStats stats{sum/double(n),n%2 ? numbers[n/2] : (numbers[n/2-1]+numbers[n/2])/2,
        numbers[size_t(std::ceil(0.95*double(n)))-1],sum,n};
    prepared[dispatch].push_back({definitions.find(name)->second,stats,expected,std::move(invalid)});
  }
  // Publish only after every group, registration and counter series validates.
  // Counter captures stay separate from the timestamp series and its heat map.
  for (size_t i=0;i<prepared.size();++i) analytics.dispatches[i].cache_counters=std::move(prepared[i]);
  analytics.cache_samples_per_group=expected;analytics.cache_capture_groups=uint32_t(groups.size());
  return {};
}
}

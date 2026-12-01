#include "dispatch_analytics.hpp"
#include <algorithm>
#include <cmath>
#include <numeric>

namespace zero {
namespace {
TimingStats stats(std::vector<double> values) {
  if (values.empty()) return {};
  std::ranges::sort(values);
  const size_t n = values.size();
  const double sum = std::accumulate(values.begin(),values.end(),0.0);
  return {sum/double(n), n%2 ? values[n/2] : (values[n/2-1]+values[n/2])/2,
          values[size_t(std::ceil(0.95*double(n)))-1],sum,n};
}
TimingRow row(const std::vector<double>& values, double gpu_sum, size_t invocations) {
  TimingRow r{stats(values),{},invocations};
  if (gpu_sum > 0) r.pct_gpu = 100*r.us.sum/gpu_sum;
  return r;
}
bool nonnegative(double x) { return std::isfinite(x) && x >= 0; }
}

Result<HeatPolicy> resolve_heat_policy(const AnalyticsOptions& o, std::string_view mode) {
  HeatPolicy p;
  if (mode == "decode") { p.dispatch={0.85,0.35}; p.block={2.3,1.8}; }
  for (auto* level : {&p.dispatch,&p.block,&p.shader}) {
    if (o.hot_pct) level->hot_pct=*o.hot_pct;
    if (o.warm_pct) level->warm_pct=*o.warm_pct;
  }
  if (o.block_hot_pct) p.block.hot_pct=*o.block_hot_pct;
  if (o.block_warm_pct) p.block.warm_pct=*o.block_warm_pct;
  for (auto level : {p.dispatch,p.block,p.shader})
    if (!nonnegative(level.hot_pct) || !nonnegative(level.warm_pct) || level.hot_pct < level.warm_pct)
      return failure("heat thresholds must be finite, nonnegative and hot >= warm at every level");
  return p;
}

Result<GraphAnalytics> analyze_dispatches(const DispatchGraph& g, const CaptureMetadata& metadata,
    std::span<const GraphTimingSample> samples, const AnalyticsOptions& options) {
  ZERO_ASSIGN(heat,resolve_heat_policy(options,metadata.mode));
  if (!options.register_budget || !options.fusion_register_limit)
    return failure("invalid analytics thresholds");
  ZERO_ASSIGN(identity,graph_identity(g));
  GraphAnalytics result;
  result.metadata = metadata; result.options = options; result.graph_id = identity;
  result.heat = heat;
  result.dispatches.resize(g.dispatches.size()); result.scopes.resize(g.scopes.size());
  if (samples.empty()) return result;
  if (metadata.workload_id.empty()) return failure("profile requires a workload identity");
  std::vector<uint32_t> order;
  std::vector<bool> recorded(g.dispatches.size());
  for (const auto& c : g.commands) if (!c.is_barrier) {
    if (recorded[c.dispatch]) return failure("duplicate graph registration in replay");
    recorded[c.dispatch] = true; order.push_back(c.dispatch);
  }
  if (order.empty()) return failure("profile has no recorded dispatches");
  std::vector<std::vector<double>> durations(g.dispatches.size()), starts(g.dispatches.size()), ends(g.dispatches.size());
  std::vector<std::vector<double>> scope_values(g.scopes.size()), gap_values;
  std::map<std::string,std::vector<double>> shader_values;
  std::map<std::string,size_t> shader_counts;
  std::map<int32_t,std::vector<double>> block_values;
  std::map<int32_t,size_t> block_counts;
  std::vector<double> gpu_values, walls, sums, gaps, overlaps;
  std::vector<size_t> traffic_count(g.dispatches.size());
  std::vector<long double> traffic_bytes(g.dispatches.size());
  double total_wall = 0; uint64_t tokens = 0;
  for (size_t index = 1; index < order.size(); ++index) {
    const auto from = order[index-1], to = order[index];
    if (g.dispatches[from].submission != g.dispatches[to].submission) continue;
    uint32_t boundary = DispatchGraph::no_barrier;
    bool between = false;
    for (const auto& c : g.commands) {
      if (!c.is_barrier && c.dispatch == to) break;
      if (!c.is_barrier && c.dispatch == from) between = true;
      if (between && c.is_barrier) boundary = uint32_t(&c-g.commands.data());
    }
    result.gaps.push_back({from,to,boundary,{}}); gap_values.emplace_back();
  }
  for (const auto& sample : samples) {
    if (sample.graph_id != identity || sample.workload_id != metadata.workload_id)
      return failure("profile graph or workload identity mismatch");
    if (sample.entries.size() != order.size() || sample.gpu_pass_us.empty() ||
        !nonnegative(sample.wall_ms) || !nonnegative(sample.timestamp_resolution_us))
      return failure("incomplete profile sample or invalid wall time/resolution");
    double gpu = 0;
    if (sample.gpu_pass_us.size() != size_t(g.dispatches[order.back()].submission)+1)
      return failure("GPU pass coverage differs from the graph");
    if (sample.completed_tokens != samples.front().completed_tokens)
      return failure("completed token shape changed between samples");
    for (auto pass : sample.gpu_pass_us) {
      if (!nonnegative(pass)) return failure("invalid GPU pass interval");
      gpu += pass;
    }
    if (!std::isfinite(gpu)) return failure("GPU pass sum overflow");
    std::vector<const DispatchInterval*> by_id(g.dispatches.size());
    std::vector<std::vector<std::pair<double,int>>> edges(sample.gpu_pass_us.size());
    std::vector<double> scope_sum(g.scopes.size()); std::map<std::string,double> shader_sum;
    std::map<int32_t,double> block_sum;
    double sum = 0, positive = 0, overlap = 0;
    for (const auto& e : sample.entries) {
      if (e.dispatch >= by_id.size() || !recorded[e.dispatch] || by_id[e.dispatch] ||
          e.pass >= sample.gpu_pass_us.size() || e.pass != g.dispatches[e.dispatch].submission ||
          !nonnegative(e.start_us) || !nonnegative(e.dispatch_us) ||
          e.start_us+e.dispatch_us > sample.gpu_pass_us[e.pass]+1e-6)
        return failure("invalid, duplicate or out-of-scope dispatch interval");
      by_id[e.dispatch] = &e;
      durations[e.dispatch].push_back(e.dispatch_us); starts[e.dispatch].push_back(e.start_us);
      ends[e.dispatch].push_back(e.start_us+e.dispatch_us);
      scope_sum[g.dispatches[e.dispatch].scope] += e.dispatch_us;
      shader_sum[g.dispatches[e.dispatch].shader] += e.dispatch_us;
      ++shader_counts[g.dispatches[e.dispatch].shader]; sum += e.dispatch_us;
      const auto logical = g.scopes[g.dispatches[e.dispatch].scope].logical;
      if (logical >= 0) { block_sum[logical] += e.dispatch_us; ++block_counts[logical]; }
      edges[e.pass].emplace_back(e.start_us,1); edges[e.pass].emplace_back(e.start_us+e.dispatch_us,-1);
      auto& d = result.dispatches[e.dispatch];
      d.runtime_grid_samples += e.runtime_grid.has_value();
      if (e.runtime_grid && std::ranges::find(d.runtime_grids,*e.runtime_grid) == d.runtime_grids.end())
        d.runtime_grids.push_back(*e.runtime_grid);
      if (e.traffic && !e.traffic->provenance.empty()) {
        ++traffic_count[e.dispatch];
        traffic_bytes[e.dispatch] += static_cast<long double>(e.traffic->bytes_read)+e.traffic->bytes_written;
        if (!d.traffic) d.traffic = e.traffic;
        else if (d.traffic->bytes_read != e.traffic->bytes_read || d.traffic->bytes_written != e.traffic->bytes_written ||
                 d.traffic->provenance != e.traffic->provenance) d.traffic->provenance = "varying model";
      }
    }
    for (size_t i = 0; i < result.gaps.size(); ++i) {
      const auto& gap = result.gaps[i];
      const auto& a = *by_id[gap.producer]; const auto& b = *by_id[gap.consumer];
      const double value = std::max(0.0,b.start_us-a.start_us-a.dispatch_us);
      gap_values[i].push_back(value); positive += value;
    }
    for (auto& pass_edges : edges) {
      std::ranges::sort(pass_edges);
      int active = 0; double previous = 0;
      for (auto [time,delta] : pass_edges) {
        overlap += std::max(0,active-1)*(time-previous); active += delta; previous = time;
      }
    }
    for (size_t i = 0; i < scope_sum.size(); ++i) scope_values[i].push_back(scope_sum[i]);
    for (auto& [shader,value] : shader_sum) shader_values[shader].push_back(value);
    for (auto [logical,value] : block_sum) block_values[logical].push_back(value);
    if (!std::isfinite(sum) || !std::isfinite(positive) || !std::isfinite(overlap))
      return failure("profile aggregate overflow");
    gpu_values.push_back(gpu); walls.push_back(sample.wall_ms); sums.push_back(sum);
    gaps.push_back(positive); overlaps.push_back(overlap); total_wall += sample.wall_ms; tokens += sample.completed_tokens;
  }
  result.available = true; result.gpu_pass_us = stats(gpu_values); result.wall_ms = stats(walls);
  result.dispatch_sum_us = stats(sums); result.positive_gaps_us = stats(gaps); result.overlap_us = stats(overlaps);
  if (total_wall > 0 && tokens) result.wall_tokens_per_second = 1000.0*double(tokens)/total_wall;
  for (uint32_t i = 0; i < durations.size(); ++i) {
    auto& d = result.dispatches[i]; d.timing = row(durations[i],result.gpu_pass_us.sum,durations[i].size());
    d.start_us = stats(starts[i]); d.end_us = stats(ends[i]);
    bool resolved = true;
    for (size_t s = 0; s < samples.size() && s < durations[i].size(); ++s)
      resolved &= durations[i][s] > samples[s].timestamp_resolution_us;
    if (traffic_count[i] == samples.size() && d.traffic && d.traffic->provenance != "varying model" && d.timing.us.sum > 0 && resolved)
      d.modeled_effective_gbs = double(traffic_bytes[i]/(d.timing.us.sum*1000));
    if (traffic_count[i] != samples.size() || (d.traffic && d.traffic->provenance == "varying model")) d.traffic.reset();
  }
  for (uint32_t i = 0; i < scope_values.size(); ++i) {
    const auto count = std::ranges::count_if(order,[&](auto d){return g.dispatches[d].scope == i;});
    result.scopes[i] = row(scope_values[i],result.gpu_pass_us.sum,size_t(count)*samples.size());
  }
  for (auto& [shader,values] : shader_values) result.shaders[shader] = row(values,result.gpu_pass_us.sum,shader_counts[shader]);
  for (auto& [logical,values] : block_values) result.logical_blocks[logical] = row(values,result.gpu_pass_us.sum,block_counts[logical]);
  std::vector<std::pair<int32_t,TimingRow>> blocks(result.logical_blocks.begin(),result.logical_blocks.end());
  std::ranges::stable_sort(blocks,{},[](const auto& b){return -b.second.us.sum;});
  for (const auto& [logical,unused] : blocks) {
    if (result.hottest_scopes.size() == options.hot_blocks) break;
    uint32_t hottest = UINT32_MAX;
    for (uint32_t s = 0; s < g.scopes.size(); ++s)
      if (g.scopes[s].logical == logical && (hottest == UINT32_MAX || result.scopes[s].us.sum > result.scopes[hottest].us.sum)) hottest = s;
    if (hottest != UINT32_MAX) result.hottest_scopes.push_back(hottest);
  }
  for (size_t i = 0; i < result.gaps.size(); ++i) result.gaps[i].us = stats(gap_values[i]);
  return result;
}
}

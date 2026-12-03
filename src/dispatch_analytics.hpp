#pragma once
#include "dispatch_graph.hpp"
#include "gpu_cache.hpp"
#include <map>
#include <optional>

namespace zero {
struct ModeledTraffic {
  uint64_t bytes_read = 0, bytes_written = 0;
  std::string provenance;
};
struct DispatchInterval {
  uint32_t dispatch = 0, pass = 0;
  double start_us = 0, dispatch_us = 0;
  std::optional<std::array<uint32_t,3>> runtime_grid{};
  std::optional<ModeledTraffic> traffic{};
  std::vector<CacheCounterValue> cache_counters{};
};
struct GraphTimingSample {
  uint64_t graph_id = 0;
  std::string workload_id;
  std::vector<double> gpu_pass_us;
  std::vector<DispatchInterval> entries;
  double wall_ms = 0, timestamp_resolution_us = 0;
  uint32_t completed_tokens = 0;
};
struct CaptureMetadata {
  std::string revision = "unavailable", working_tree = "unavailable", device = "unavailable";
  std::string mode = "static", workload_id, timing_scope;
  std::string hardware_reference = "task.md: Arc 140T Xe-LPG+, dual-channel DDR5-5600; 89.6 GB/s theoretical DRAM peak; sustainable bandwidth unavailable";
  uint32_t prompt_tokens = 0, context_begin = 0, context_end = 0, warmup_samples = 0;
  std::vector<uint32_t> active_batches;
};
struct AnalyticsOptions {
  std::optional<double> hot_pct, warm_pct, block_hot_pct, block_warm_pct;
  uint32_t hot_blocks = 2, register_budget = 64, fusion_register_limit = 45;
  std::string threshold_provenance = "display policy; register/fusion budgets from task.md";
};
struct HeatThresholds { double hot_pct = 10, warm_pct = 2; };
struct HeatPolicy { HeatThresholds dispatch, block, shader; };
[[nodiscard]] Result<HeatPolicy> resolve_heat_policy(const AnalyticsOptions&, std::string_view mode);
struct TimingStats {
  double mean = 0, median = 0, p95 = 0, sum = 0;
  size_t samples = 0;
};
struct TimingRow {
  TimingStats us;
  std::optional<double> pct_gpu;
  size_t invocations = 0;
};
struct GapTiming {
  uint32_t producer, consumer, barrier_command;
  TimingStats us;
};
struct RejectedCacheSample {
  uint32_t sample=0; // One-based capture ordinal within this counter's group.
  CacheCounterValue value;
};
struct CacheCounterStats {
  CacheCounter counter;
  TimingStats bytes;
  uint32_t attempted_samples=0;
  std::vector<RejectedCacheSample> rejected;
};
struct DispatchAnalytics {
  TimingRow timing;
  TimingStats start_us, end_us;
  std::vector<std::array<uint32_t,3>> runtime_grids;
  size_t runtime_grid_samples = 0;
  std::optional<ModeledTraffic> traffic;
  std::optional<double> modeled_effective_gbs;
  std::vector<CacheCounterStats> cache_counters;
};
struct GraphAnalytics {
  CaptureMetadata metadata;
  AnalyticsOptions options;
  HeatPolicy heat;
  uint64_t graph_id = 0;
  bool available = false;
  TimingStats gpu_pass_us, wall_ms, dispatch_sum_us, positive_gaps_us, overlap_us;
  std::optional<double> wall_tokens_per_second;
  std::vector<DispatchAnalytics> dispatches;
  std::vector<TimingRow> scopes;
  std::map<std::string,TimingRow> shaders;
  std::map<int32_t,TimingRow> logical_blocks;
  std::vector<GapTiming> gaps;
  std::vector<uint32_t> hottest_scopes;
  uint32_t cache_samples_per_group = 0, cache_capture_groups = 0;
};
[[nodiscard]] Result<uint64_t> graph_identity(const DispatchGraph&);
[[nodiscard]] Result<GraphAnalytics> analyze_dispatches(const DispatchGraph&, const CaptureMetadata&,
    std::span<const GraphTimingSample>, const AnalyticsOptions& = {});
[[nodiscard]] Status attach_cache_profiles(GraphAnalytics&, const DispatchGraph&,
    std::span<const GraphTimingSample>, uint32_t samples_per_group);
}

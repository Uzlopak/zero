#pragma once

#include "status.hpp"
#include "vk_buffer.hpp"
#include "vk_pipeline.hpp"
#include "dispatch_graph.hpp"
#include "gpu_cache_query.hpp"
#include <cstring>
#include <algorithm>
#include <string_view>
#include <initializer_list>
#include <memory>
#include <optional>
#include <span>
#include <string>
#include <vector>
#include <unordered_map>

namespace zero {
struct KernelBinding {
  uint32_t index;
  const Buffer& buffer;
  bool writes = false;
};

struct KernelMeasurement {
  std::string name;
  PipelineDiagnostics diagnostics;
  uint64_t modeled_bytes;
};

struct KernelProfileEntry {
  std::string name;
  double gpu_ms{};
  uint64_t modeled_bytes{};
  double start_ms{};    // from the submission's first timestamp
  uint32_t dispatch{};  // registration index in the recorded graph
  std::optional<std::array<uint32_t,3>> runtime_grid{};
  std::vector<CacheCounterValue> cache_counters{};
};

struct KernelProfile {
  std::vector<KernelProfileEntry> entries;
  double total_ms{};
  double timestamp_resolution_us{};
  std::shared_ptr<const DispatchGraph> graph;
};

// Indirect arguments over a run of dispatches, so that a shader can skip them:
// each gated dispatch takes the next slot, whose grid is kept in `grids` and
// copied to or cleared in `args` by the deciding shader.
struct KernelGate {
  static constexpr uint32_t kSlots = 64;
  [[nodiscard]] static Result<KernelGate> create(VkDeviceContext&);
  Buffer args, grids;
  // Between submissions the host lets the gated dispatches run or skips them.
  void open() { std::memcpy(args.mapped(), grids.mapped(), args.size()); }
  void close() { std::memset(args.mapped(), 0, args.size()); }
  uint32_t used = 0;
};

// Records all dependent dispatches once. Inputs and intermediate buffers must
// outlive the batch. A submission is complete before mapped outputs are read.
class KernelBatch {
 public:
  [[nodiscard]] static Result<KernelBatch> create(VkDeviceContext&, uint32_t capacity = 64);
  KernelBatch(KernelBatch&&) noexcept;
  ~KernelBatch();
  KernelBatch(const KernelBatch&) = delete;
  KernelBatch& operator=(const KernelBatch&) = delete;

  [[nodiscard]] Status add(std::string name, std::string_view shader, PipelineSpec,
           std::array<uint32_t, 3> grid, std::initializer_list<KernelBinding>,
           uint64_t modeled_bytes = 0, const Buffer* indirect = nullptr,
           VkDeviceSize indirect_offset = 0, DispatchTensorShape tensor_shape = {});
  // Released bytes count logical buffer owners. Arena backing memory can remain
  // reserved until graph destruction, even after an aliased owner is released.
  struct AliasSummary { size_t buffers = 0, slots = 0; uint64_t released_bytes = 0; };
  // Before prepare(): rebinds buffers whose contents live only within one
  // submission onto shared memory (see kernel_alias.hpp for the rules). The
  // caller retains the owner buffers; shared-away Buffer objects become empty
  // after pending descriptors and dispatch dependencies have been rebound.
  // Materialize deferred survivors before prepare() publishes the descriptors.
  [[nodiscard]] Result<AliasSummary> alias_transient(std::span<Buffer* const> transient, bool compact = false);
  const AliasSummary& aliases() const { return aliases_; }
  [[nodiscard]] Status prepare(size_t tail_dispatches = 0, bool carries_state = false);
  [[nodiscard]] Status run(bool profile_dispatches = false, const std::function<Status()>& on_submitted = {});
  [[nodiscard]] Status run_prefix(const std::function<Status()>& on_submitted = {}, bool profile_dispatches = false);
  size_t compute_barriers() const { return compute_barriers_; }
  struct Times {
    // Per-dispatch arrays use registration IDs, even when replay is reordered.
    std::vector<double> dispatch_ms;
    std::vector<double> dispatch_start_ms;
    double total_ms = 0.0;
    [[nodiscard]] Result<double> idle_ms() const;
  };
  [[nodiscard]] Result<Times> timings() const;
  [[nodiscard]] Result<KernelProfile> profile() const;
  const std::vector<KernelMeasurement>& measurements() const { return measurements_; }
  [[nodiscard]] Status set_scope(DispatchScope);
  // Dispatches added while a gate is set are indirect through it; nullptr ends.
  void set_gate(KernelGate* gate) { gate_ = gate; }
  [[nodiscard]] Result<const DispatchGraph*> recorded_graph() const;

 private:
  KernelBatch(VkDeviceContext&, uint32_t capacity);
  [[nodiscard]] Status initialize();
  struct Program;
  struct Dispatch;
  [[nodiscard]] Status record(uint32_t command_index, size_t count);
  [[nodiscard]] Status prepare_cache_profile(uint32_t command_index, size_t count);
  void destroy();
  VkDeviceContext& ctx_;
  const uint32_t capacity_;
  Buffer unused_descriptor_;
  VkCommandPool command_pool_{};
  VkDescriptorPool descriptors_{};
  VkQueryPool queries_{};
  std::array<VkCommandBuffer, 4> commands_{};
  std::vector<std::unique_ptr<Program>> programs_;
  std::vector<Dispatch> dispatches_;
  std::vector<KernelMeasurement> measurements_;
  std::array<std::vector<uint32_t>,4> replay_orders_;
  std::array<bool, 4> recorded_{};
  size_t prefix_count_ = 0;
  bool carries_state_ = false;
  std::optional<uint32_t> last_command_;
  size_t compute_barriers_ = 0;
  DispatchGraph graph_{{{"Unscoped"}}};
  uint32_t graph_scope_ = 0;
  std::unordered_map<VkBuffer, uint32_t> graph_buffers_;
  KernelGate* gate_ = nullptr;
  AliasSummary aliases_;
  DispatchGraph prefix_graph_;
  mutable std::array<std::shared_ptr<const DispatchGraph>,2> profile_graphs_;
  std::unique_ptr<GpuCacheQuery> cache_queries_;
  std::array<std::optional<uint32_t>,4> recorded_cache_groups_;
};

[[nodiscard]] Result<Buffer> kernel_buffer(VkDeviceContext&, size_t bytes);
template<class T>
[[nodiscard]] Result<Buffer> kernel_upload(VkDeviceContext& ctx, std::span<const T> values) {
  ZERO_ASSIGN(buffer, kernel_buffer(ctx, values.size_bytes()));
  std::ranges::copy(values, buffer.template data<T>());
  return buffer;
}

[[nodiscard]] Result<float> kernel_max_error(std::span<const float> actual, std::span<const float> expected);
[[nodiscard]] Status require_kernel_accuracy(std::string_view name, float max_error, float limit = 1e-2f);
bool run_non_moe_tests();
int benchmark_non_moe(const std::string& path, std::optional<uint32_t> layer = {});
}

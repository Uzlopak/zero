#pragma once
#include "status.hpp"

#include <vulkan/vulkan.h>
#include <array>
#include <cstdint>
#include <span>
#include <optional>
#include <string>
#include <vector>

namespace zero {
struct GraphAnalytics;
struct DispatchScope {
  std::string label;
  int32_t block = -1, pass = -1, logical = -1;
};
struct DispatchBufferUse {
  uint32_t buffer, binding;
  uint64_t bytes;
  bool writes;
};
struct DispatchTensorShape {
  // Logical dimensions supplied by the builder, independent of buffer capacity.
  std::array<uint32_t,3> auxiliary_rows{};
  uint32_t moe_top_k = 0, moe_experts = 0, head_visible_vocab = 0;
};
struct RecordedDispatch {
  std::string name, shader;
  uint32_t scope, registers;
  std::array<uint32_t, 3> grid;
  std::vector<DispatchBufferUse> buffers;
  uint32_t indirect_buffer = 0;
  uint64_t indirect_offset = 0;
  std::array<uint32_t,3> workgroup{};
  std::array<uint32_t,5> specialization{};
  uint64_t shader_hash = 0;
  uint32_t submission = 0;
  std::optional<uint32_t> source_registration{};
  std::optional<uint32_t> subgroup{}, requested_subgroup{}, grfs{}, slm_bytes{}, spills{}, fills{};
  DispatchTensorShape tensor_shape{};
};
struct RecordedCommand {
  // A barrier is copied at the vkCmdPipelineBarrier2 call. Dispatch indices
  // refer to registrations, while commands preserve actual recording order.
  bool is_barrier = false;
  uint32_t dispatch = 0;
  VkMemoryBarrier2 barrier{VK_STRUCTURE_TYPE_MEMORY_BARRIER_2,nullptr,0,0,0,0};
  std::string purpose{};
};
enum class BufferHazard { raw, war, waw };
struct DispatchDependency {
  uint32_t producer, consumer, buffer, barrier_command;
  BufferHazard hazard;
};
struct FusionCandidate {
  uint32_t producer, consumer, barrier_command;
};
struct DispatchGraph {
  static constexpr uint32_t no_barrier = UINT32_MAX;
  std::vector<DispatchScope> scopes;
  std::vector<RecordedDispatch> dispatches{};
  std::vector<RecordedCommand> commands{};
  uint64_t released_transient_bytes = 0; // Logical aliased capacity, not driver memory reclaimed.
  [[nodiscard]] Result<std::vector<DispatchDependency>> dependencies() const;
  [[nodiscard]] Result<std::vector<FusionCandidate>> fusion_candidates(uint32_t register_limit = 45) const;
  [[nodiscard]] Result<std::string> mermaid(std::span<const uint32_t> detail_scopes,
                                           const GraphAnalytics* analytics = nullptr) const;
};

bool run_dispatch_graph_tests();
}

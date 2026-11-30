#pragma once
#include "vk_device.hpp"
#include <array>
#include <string>

namespace zero {
enum DescriptorBinding : uint32_t {
  kInputX=0, kRmsNormWeight=1, kRouterWeight=2, kGateWeights=3,
  kUpWeights=4, kDownWeights=5, kSwiGluHandoff=6, kOutputY=7, kDispatchState=8,
  kRoutingScratch=9, kGateUpScale=10, kDownScale=11,
};
// weight_format 0 is the Step 1 Q4_K ABI; 1 is fused Gate+Up/Down NVFP4.
struct PipelineSpec {
  uint32_t batch_m=4, hidden=2048, intermediate=768, experts=128, weight_format=0;
  bool full_subgroups=false;
  uint32_t storage_bindings=12;
};
struct PipelineDiagnostics {
  uint32_t subgroup_size=0, registers=0, spills=0, fills=0, slm_bytes=0;
  bool available=false, register_spill_stats=false;
  bool workgroup_memory_stats=false;
  uint64_t send_count=0, cycle_count=0, instruction_count=0;
  bool live_register_stats=false, spill_stats=false, fill_stats=false;
};
class ComputePipeline {
 public:
  ComputePipeline() = default;
  [[nodiscard]] static Result<ComputePipeline> create(VkDeviceContext&, const std::string&, const PipelineSpec&);
  ~ComputePipeline();
  ComputePipeline(const ComputePipeline&) = delete;
  ComputePipeline& operator=(const ComputePipeline&) = delete;
  ComputePipeline(ComputePipeline&&) noexcept;
  ComputePipeline& operator=(ComputePipeline&&) noexcept;
  VkPipeline pipeline() const { return pipeline_; }
  VkPipelineLayout layout() const { return layout_; }
  VkDescriptorSetLayout descriptor_set_layout() const { return descriptor_set_layout_; }
  uint32_t subgroup_size() const { return subgroup_size_; }
  std::array<uint32_t,3> workgroup_size() const { return workgroup_size_; }
  uint64_t shader_hash() const { return shader_hash_; }
  [[nodiscard]] Result<PipelineDiagnostics> diagnostics(bool log_statistics = true) const;
  [[nodiscard]] Status dispatch(VkCommandBuffer, uint32_t x=1, uint32_t y=1, uint32_t z=1) const;
  [[nodiscard]] Status dispatch_indirect(VkCommandBuffer, VkBuffer, VkDeviceSize offset) const;
 private:
  void swap(ComputePipeline&) noexcept;
  VkDevice device_{}; VkPipeline pipeline_{}; VkPipelineLayout layout_{};
  VkDescriptorSetLayout descriptor_set_layout_{}; uint32_t subgroup_size_{};
  std::array<uint32_t,3> max_groups_{};
  std::array<uint32_t,3> workgroup_size_{};
  uint64_t shader_hash_{};
};

class PhasePipelines {
 public:
  static constexpr uint32_t kTimestampCount = 6;

  PhasePipelines() = default;
  [[nodiscard]] static Result<PhasePipelines> create(VkDeviceContext&, PipelineSpec);
  ~PhasePipelines();
  PhasePipelines(const PhasePipelines&) = delete;
  PhasePipelines& operator=(const PhasePipelines&) = delete;
  PhasePipelines(PhasePipelines&&) noexcept;
  PhasePipelines& operator=(PhasePipelines&&) noexcept;

  VkDescriptorSetLayout descriptor_set_layout() const { return descriptor_set_layout_; }
  // The timestamp slots hold start/end pairs in Route, GateUpSwiGLU, Down order.
  [[nodiscard]] Status record(VkCommandBuffer, VkDescriptorSet, VkQueryPool) const;
  [[nodiscard]] Result<std::array<PipelineDiagnostics, 3>> diagnostics() const;
  [[nodiscard]] static Status require_diagnostics(const std::array<PipelineDiagnostics, 3>&);

 private:
  void destroy_resources();
  void swap(PhasePipelines&) noexcept;
  VkDevice device_{};
  PipelineSpec spec_{};
  VkDescriptorSetLayout descriptor_set_layout_{};
  VkPipelineLayout layout_{};
  std::array<VkPipeline, 3> pipelines_{};
  VkPipeline route_finalize_{};
};
}


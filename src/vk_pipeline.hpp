#pragma once
#include "vk_device.hpp"
#include <string>
#include <vector>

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
};
struct PipelineDiagnostics {
  uint32_t subgroup_size=0, registers=0, spills=0, fills=0, slm_bytes=0;
  bool available=false, register_spill_stats=false;
};
class ComputePipeline {
 public:
  ComputePipeline() = default;
  ComputePipeline(VkDeviceContext&, const std::string&, const PipelineSpec&);
  ~ComputePipeline();
  VkPipeline pipeline() const { return pipeline_; }
  VkPipelineLayout layout() const { return layout_; }
  VkDescriptorSetLayout descriptor_set_layout() const { return descriptor_set_layout_; }
  uint32_t subgroup_size() const { return subgroup_size_; }
  PipelineDiagnostics diagnostics() const;
  void dispatch(VkCommandBuffer, uint32_t x=1, uint32_t y=1, uint32_t z=1) const;
 private:
  VkDeviceContext* ctx_{}; VkPipeline pipeline_{}; VkPipelineLayout layout_{};
  VkDescriptorSetLayout descriptor_set_layout_{}; uint32_t subgroup_size_{16};
};
}


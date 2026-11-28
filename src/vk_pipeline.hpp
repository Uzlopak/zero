#pragma once
#include "vk_device.hpp"
#include <string>
#include <vector>

namespace zero {
struct PipelineSpec { uint32_t batch_m=4, hidden=2048, intermediate=768, experts=128; };
class ComputePipeline {
 public:
  ComputePipeline() = default;
  ComputePipeline(VkDeviceContext&, const std::string&, const PipelineSpec&);
  ~ComputePipeline();
  VkPipeline pipeline() const { return pipeline_; }
  VkPipelineLayout layout() const { return layout_; }
  VkDescriptorSetLayout descriptor_set_layout() const { return descriptor_set_layout_; }
  uint32_t subgroup_size() const { return subgroup_size_; }
  void dispatch(VkCommandBuffer, uint32_t x=1, uint32_t y=1, uint32_t z=1) const;
 private:
  VkDeviceContext* ctx_{}; VkPipeline pipeline_{}; VkPipelineLayout layout_{};
  VkDescriptorSetLayout descriptor_set_layout_{}; uint32_t subgroup_size_{16};
};
}


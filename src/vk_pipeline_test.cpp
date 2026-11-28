#include "vk_pipeline.hpp"

#include <cassert>

namespace zero {

// Kept as a small colocated module so the integration test can call the same
// checks without constructing a second Vulkan context or owning a main().
void vk_pipeline_test(const ComputePipeline& pipeline) {
  assert(pipeline.pipeline() != VK_NULL_HANDLE);
  assert(pipeline.layout() != VK_NULL_HANDLE);
  assert(pipeline.subgroup_size() == 16);
}

}  // namespace zero

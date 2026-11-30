#pragma once
#include "status.hpp"
#include <vulkan/vulkan.h>
#include <cstdint>
#include <span>

namespace zero {
// Reduction trees, subgroup scratch and XMX lane mappings are a SIMD16 ABI.
inline constexpr uint32_t kKernelSubgroupSize = 16;
struct ComputeSubgroupSupport {
  uint32_t default_size=0, min_size=0, max_size=0, max_workgroup_subgroups=0;
  VkShaderStageFlags supported_stages=0, required_size_stages=0;
  bool size_control=false, full_subgroups=false;
};
[[nodiscard]] Status require_kernel_subgroup(const ComputeSubgroupSupport&, uint32_t requested_size,
                                             bool full_subgroups);
[[nodiscard]] Status require_subgroup_executables(std::span<const VkPipelineExecutablePropertiesKHR>,
                                                 uint32_t requested_size);
}

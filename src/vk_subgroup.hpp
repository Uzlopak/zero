#pragma once
#include "status.hpp"
#include <vulkan/vulkan.h>
#include <cstdint>
#include <span>
#include <string_view>

namespace zero {
// Unported reduction trees and fragment mappings retain their SIMD16 ABI.
inline constexpr uint32_t kLegacySubgroupSize = 16;
// Only explicitly ported shaders/modes use SIMD8. Unknown modules retain 16.
uint32_t kernel_subgroup_size(std::string_view module, uint32_t operation=UINT32_MAX);
struct ComputeSubgroupSupport {
  uint32_t default_size=0, min_size=0, max_size=0, max_workgroup_subgroups=0;
  VkShaderStageFlags supported_stages=0, required_size_stages=0;
  bool size_control=false, full_subgroups=false;
  VkSubgroupFeatureFlags operations=0;
};
[[nodiscard]] Status require_kernel_subgroup(const ComputeSubgroupSupport&, uint32_t requested_size,
                                             bool full_subgroups);
[[nodiscard]] Status require_subgroup_executables(std::span<const VkPipelineExecutablePropertiesKHR>,
                                                 uint32_t requested_size);
}

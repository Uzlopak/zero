#include "vk_subgroup.hpp"
#include <bit>
#include <string>

namespace zero {
Status require_kernel_subgroup(const ComputeSubgroupSupport& support, uint32_t requested, bool full) {
  if (!std::has_single_bit(requested)) return failure("subgroup size must be a nonzero power of two");
  // Changing the host request alone cannot port the reduction trees, scratch
  // indexing or cooperative-matrix fragments to a different subgroup width.
  if (requested!=16)
    return failure("shader ABI requires subgroup size 16; requested "+std::to_string(requested),ErrorCode::unsupported);
  if (!support.size_control || !(support.supported_stages&VK_SHADER_STAGE_COMPUTE_BIT) ||
      !(support.required_size_stages&VK_SHADER_STAGE_COMPUTE_BIT) ||
      requested<support.min_size || requested>support.max_size || !support.max_workgroup_subgroups)
    return failure("explicit compute subgroup size "+std::to_string(requested)+" is unavailable",ErrorCode::unsupported);
  if (full && !support.full_subgroups)
    return failure("compute full subgroups feature is not enabled",ErrorCode::unsupported);
  return {};
}
Status require_subgroup_executables(std::span<const VkPipelineExecutablePropertiesKHR> executables,uint32_t requested) {
  if (executables.empty()) return failure("no pipeline executable subgroup width reported",ErrorCode::validation);
  for (const auto& executable : executables)
    if (executable.subgroupSize!=requested)
      return failure("pipeline executable subgroup size "+std::to_string(executable.subgroupSize)+
          " differs from requested "+std::to_string(requested),ErrorCode::validation);
  return {};
}
}

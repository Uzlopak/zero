#pragma once
#include "status.hpp"
#include <span>
#include <vulkan/vulkan.h>

namespace zero {
inline void publish_moe_readback(VkCommandBuffer command) {
  VkMemoryBarrier barrier{};
  barrier.sType=VK_STRUCTURE_TYPE_MEMORY_BARRIER;
  barrier.srcAccessMask=VK_ACCESS_SHADER_WRITE_BIT;
  barrier.dstAccessMask=VK_ACCESS_HOST_READ_BIT;
  vkCmdPipelineBarrier(command,VK_PIPELINE_STAGE_COMPUTE_SHADER_BIT,VK_PIPELINE_STAGE_HOST_BIT,
                       0,1,&barrier,0,nullptr,0,nullptr);
}

// The scalar queues claim one row per physical SIMD8 subgroup. Each subgroup
// can claim one index past the last row before it leaves its loop.
[[nodiscard]] inline Status check_scalar_completion(std::span<const uint32_t,4> state, uint32_t grid,
                                                    uint64_t gate_rows, uint64_t down_rows) {
  const auto complete = [&](uint32_t claimed, uint64_t rows) {
    return claimed >= rows && uint64_t(claimed)-rows <= uint64_t(grid)*16;
  };
  if (state[0]!=0x33333333u || state[1]!=(0x40000000u|grid) ||
      !complete(state[2],gate_rows) || !complete(state[3],down_rows))
    return failure("scalar MoE dispatch incomplete at grid="+std::to_string(grid)+
                   " arrivals="+std::to_string(state[1])+" gate_claims="+std::to_string(state[2])+
                   " down_claims="+std::to_string(state[3]),ErrorCode::vulkan);
  return {};
}
}

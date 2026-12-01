#include "vk_buffer_arena.hpp"
#include "startup_trace.hpp"
#include <algorithm>

namespace zero {
Status BufferArena::plan_device(std::span<const VkDeviceSize> sizes) {
  StartupScope startup("Plan aligned device weight slabs");
  std::vector<VkDeviceSize> used;
  const auto& limits=ctx_.properties().limits;
  for (auto size:sizes) {
    if (!size) return failure("weight slab plan contains an empty buffer");
    // Query the actual Vulkan requirements; logical byte totals alone miss
    // binding padding and dedicated-only requirements. This owner is unbound.
    Buffer query; query.device_=ctx_.device(); query.size_=size;
    VkBufferCreateInfo info{VK_STRUCTURE_TYPE_BUFFER_CREATE_INFO};
    info.size=size; info.usage=VK_BUFFER_USAGE_STORAGE_BUFFER_BIT; info.sharingMode=VK_SHARING_MODE_EXCLUSIVE;
    const auto created=vkCreateBuffer(ctx_.device(),&info,nullptr,&query.buffer_);
    if (created!=VK_SUCCESS) return failure("weight plan vkCreateBuffer failed: "+std::to_string(created),ErrorCode::vulkan);
    VkMemoryDedicatedRequirements dedicated{VK_STRUCTURE_TYPE_MEMORY_DEDICATED_REQUIREMENTS};
    VkMemoryRequirements2 requirements{VK_STRUCTURE_TYPE_MEMORY_REQUIREMENTS_2,&dedicated};
    VkBufferMemoryRequirementsInfo2 request{VK_STRUCTURE_TYPE_BUFFER_MEMORY_REQUIREMENTS_INFO_2,nullptr,query.buffer_};
    vkGetBufferMemoryRequirements2(ctx_.device(),&request,&requirements);
    if (dedicated.requiresDedicatedAllocation || size>small_) continue;
    const auto& req=requirements.memoryRequirements;
    const auto alignment=std::max({req.alignment,limits.minStorageBufferOffsetAlignment,limits.nonCoherentAtomSize});
    bool placed=false;
    for (size_t i=0;i<plan_.size();++i) {
      if (!(req.memoryTypeBits&(1u<<plan_[i].type)) || used[i]>UINT64_MAX-(alignment-1)) continue;
      const auto offset=(used[i]+alignment-1)&~(alignment-1);
      if (offset>chunk_ || req.size>chunk_-offset) continue;
      used[i]=offset+req.size; plan_[i].bytes=used[i]; placed=true; break;
    }
    if (!placed) {
      if (req.size>allocation_limit_) return failure("weight plan exceeds maxMemoryAllocationSize",ErrorCode::unsupported);
      ZERO_ASSIGN(type,ctx_.memory_type(req.memoryTypeBits,VK_MEMORY_PROPERTY_DEVICE_LOCAL_BIT));
      plan_.push_back({req.size,type}); used.push_back(req.size);
    }
  }
  // Replay uses the same first-fit policy. Trim every backing allocation to
  // its final occupied aligned extent, preserving all planned binding offsets.
  planned_=true;
  return {};
}
}

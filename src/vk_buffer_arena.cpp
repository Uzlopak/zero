#include "vk_buffer_arena.hpp"
#include "vk_buffer_reserve.hpp"
#include "startup_trace.hpp"
#include <algorithm>

namespace zero {
struct ArenaMemory {
  VkDevice device{};
  VkDeviceMemory memory{};
  void* mapped{};
  VkDeviceSize size{},used{};
  uint32_t type{};
  ~ArenaMemory() {
    if (mapped) vkUnmapMemory(device,memory);
    if (memory) vkFreeMemory(device,memory,nullptr);
  }
};
thread_local BufferArena* BufferArena::current_=nullptr;
thread_local BufferArena* BufferArena::device_current_=nullptr;
namespace {
Status check(VkResult result, const char* call) {
  if (result!=VK_SUCCESS) return failure(std::string(call)+" failed: "+std::to_string(result),ErrorCode::vulkan,result);
  return {};
}
}
Result<std::unique_ptr<BufferArena>> BufferArena::device_local(VkDeviceContext& ctx,VkDeviceSize slab,
    std::span<const VkDeviceSize> sizes) {
  if (!ctx.device() || !slab) return failure("device weight arena requires a device and nonzero slab size");
  VkPhysicalDeviceMaintenance3Properties maintenance{VK_STRUCTURE_TYPE_PHYSICAL_DEVICE_MAINTENANCE_3_PROPERTIES};
  VkPhysicalDeviceProperties2 properties{VK_STRUCTURE_TYPE_PHYSICAL_DEVICE_PROPERTIES_2,&maintenance};
  vkGetPhysicalDeviceProperties2(ctx.physical_device(),&properties);
  if (!maintenance.maxMemoryAllocationSize) return failure("device reports no memory allocation capacity",ErrorCode::unsupported);
  slab=std::min(slab,maintenance.maxMemoryAllocationSize);
  auto arena=std::make_unique<BufferArena>(ctx,slab,slab);
  arena->mapped_=false; arena->allocation_limit_=maintenance.maxMemoryAllocationSize;
  if (!sizes.empty()) {
    // The preferred slab limits pooling granularity, not individual SSBOs.
    // Larger tensors get their own exact backing through the same lookahead.
    arena->small_=ctx.properties().limits.maxStorageBufferRange;
    ZERO_CHECK(arena->plan_device(sizes));
  }
  return arena;
}
Result<std::shared_ptr<ArenaMemory>> BufferArena::allocate_block(VkDeviceSize bytes,uint32_t type) {
  StartupScope allocation(mapped_?"Allocate graph arena backing memory":"Allocate device-local weight slab");
  if (bytes>allocation_limit_) return failure("arena slab exceeds maxMemoryAllocationSize",ErrorCode::unsupported);
  auto block=std::make_shared<ArenaMemory>();
  block->device=ctx_.device(); block->type=type; block->size=bytes;
  VkMemoryAllocateInfo info{VK_STRUCTURE_TYPE_MEMORY_ALLOCATE_INFO};
  info.allocationSize=bytes; info.memoryTypeIndex=type;
  ZERO_CHECK(check(vkAllocateMemory(ctx_.device(),&info,nullptr,&block->memory),"vkAllocateMemory arena"));
  if (mapped_) ZERO_CHECK(check(vkMapMemory(ctx_.device(),block->memory,0,bytes,0,&block->mapped),"vkMapMemory arena"));
  allocation.add({.allocated_bytes=bytes,.allocations=1});
  return block;
}
Status BufferArena::bind(Buffer& buffer, const VkMemoryRequirements& req) {
  // All three Vulkan alignments are powers of two. Isolate atoms even though
  // these blocks are coherent; descriptor and indirect offsets remain zero.
  const auto& limits=ctx_.properties().limits;
  const auto alignment=std::max({req.alignment,limits.minStorageBufferOffsetAlignment,limits.nonCoherentAtomSize});
  std::shared_ptr<ArenaMemory> selected;
  VkDeviceSize offset=0;
  for (const auto& block:blocks_) {
    if (!(req.memoryTypeBits&(1u<<block->type)) || block->used>UINT64_MAX-(alignment-1)) continue;
    const auto next=(block->used+alignment-1)&~(alignment-1);
    if (next<=block->size && req.size<=block->size-next) { selected=block; offset=next; break; }
  }
  if (!selected) {
    const VkMemoryPropertyFlags flags=VK_MEMORY_PROPERTY_DEVICE_LOCAL_BIT|(mapped_?
        VK_MEMORY_PROPERTY_HOST_VISIBLE_BIT|VK_MEMORY_PROPERTY_HOST_COHERENT_BIT:0u);
    auto memory_type=ctx_.memory_type(req.memoryTypeBits,flags|(mapped_?VK_MEMORY_PROPERTY_HOST_CACHED_BIT:0));
    if (!memory_type) memory_type=ctx_.memory_type(req.memoryTypeBits,flags);
    if (!memory_type) return std::unexpected(std::move(memory_type.error()));
    const auto type=*memory_type;
    auto bytes=std::max(chunk_,req.size);
    if (planned_) {
      if (blocks_.size()>=plan_.size() || plan_[blocks_.size()].type!=type || plan_[blocks_.size()].bytes<req.size)
        return failure("device weight allocation differs from its slab plan",ErrorCode::internal);
      bytes=plan_[blocks_.size()].bytes;
    }
    if (reserve_) {
      StartupScope acquire("Acquire prefetched weight slab");
      ZERO_ASSIGN(block,reserve_->wait()); selected=std::move(block); reserve_.reset();
      acquire.add({.allocated_bytes=bytes,.allocations=1});
    } else {
      ZERO_ASSIGN(block,allocate_block(bytes,type)); selected=std::move(block);
    }
    blocks_.push_back(selected);
  }
  ZERO_CHECK(check(vkBindBufferMemory(ctx_.device(),buffer.buffer_,selected->memory,offset),"vkBindBufferMemory arena"));
  selected->used=offset+req.size;
  buffer.memory_=selected->memory;
  buffer.mapped_=mapped_?static_cast<uint8_t*>(selected->mapped)+offset:nullptr;
  buffer.memory_offset_=offset;
  buffer.arena_memory_=std::move(selected);
  // Vulkan allocation can overlap disk reads and GPU permutations. Keep only
  // the next bounded slab ahead, so unopened weights do not consume all RAM.
  ZERO_CHECK(prefetch());
  return {};
}
}

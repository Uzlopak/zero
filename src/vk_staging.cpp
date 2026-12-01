#include "vk_staging.hpp"
#include "startup_trace.hpp"
#include <algorithm>
#include <utility>

namespace zero {
namespace {
Status check(VkResult result,const char* operation) {
  if (result!=VK_SUCCESS)
    return failure(std::string(operation)+" failed: "+std::to_string(result),ErrorCode::vulkan);
  return {};
}
}
Result<uint32_t> detail::staging_memory_type(const VkPhysicalDeviceMemoryProperties& memory,uint32_t bits) {
  if (!bits || memory.memoryTypeCount>VK_MAX_MEMORY_TYPES) return failure("invalid staging memory types");
  constexpr VkMemoryPropertyFlags visible=VK_MEMORY_PROPERTY_HOST_VISIBLE_BIT;
  constexpr VkMemoryPropertyFlags cached=VK_MEMORY_PROPERTY_HOST_CACHED_BIT;
  constexpr VkMemoryPropertyFlags coherent=VK_MEMORY_PROPERTY_HOST_COHERENT_BIT;
  // Cached noncoherent system RAM is preferable to a coherent WC mapping;
  // staging does not require DEVICE_LOCAL and never uses a graph/weight arena.
  for (const auto flags:{visible|cached|coherent,visible|cached,visible|coherent})
    for (uint32_t i=0;i<memory.memoryTypeCount;++i)
      if ((bits&(1u<<i)) && (memory.memoryTypes[i].propertyFlags&flags)==flags) return i;
  return failure("no cached or coherent host-visible staging memory",ErrorCode::unsupported);
}
Result<detail::MappedWriteRange> detail::staging_flush_range(VkDeviceSize allocation,VkDeviceSize atom,
    VkDeviceSize offset,VkDeviceSize bytes) {
  if (!allocation || !atom || (atom&(atom-1)) || offset>allocation || bytes>allocation-offset)
    return failure("invalid staging flush range");
  if (!bytes) return MappedWriteRange{offset,0};
  const auto start=offset/atom*atom,end=offset+bytes;
  const auto padding=(atom-end%atom)%atom;
  const auto limit=end+std::min(padding,allocation-end);
  return MappedWriteRange{start,limit-start};
}
Result<StagingBuffer> StagingBuffer::create(VkDeviceContext& ctx,VkDeviceSize bytes) {
  if (!ctx.device() || !bytes || bytes>ctx.properties().limits.maxStorageBufferRange)
    return failure("staging requires an initialized device and a nonzero SSBO size");
  StagingBuffer buffer;
  buffer.device_=ctx.device(); buffer.size_=bytes; buffer.atom_=ctx.properties().limits.nonCoherentAtomSize;
  VkBufferCreateInfo info{VK_STRUCTURE_TYPE_BUFFER_CREATE_INFO};
  info.size=bytes; info.usage=VK_BUFFER_USAGE_STORAGE_BUFFER_BIT; info.sharingMode=VK_SHARING_MODE_EXCLUSIVE;
  ZERO_CHECK(check(vkCreateBuffer(buffer.device_,&info,nullptr,&buffer.buffer_),"vkCreateBuffer staging"));
  VkMemoryDedicatedRequirements dedicated{VK_STRUCTURE_TYPE_MEMORY_DEDICATED_REQUIREMENTS};
  VkMemoryRequirements2 requirements{VK_STRUCTURE_TYPE_MEMORY_REQUIREMENTS_2,&dedicated};
  VkBufferMemoryRequirementsInfo2 query{VK_STRUCTURE_TYPE_BUFFER_MEMORY_REQUIREMENTS_INFO_2,nullptr,buffer.buffer_};
  vkGetBufferMemoryRequirements2(buffer.device_,&query,&requirements);
  const auto memory=ctx.memory_properties();
  ZERO_ASSIGN(type,detail::staging_memory_type(memory,requirements.memoryRequirements.memoryTypeBits));
  buffer.properties_=memory.memoryTypes[type].propertyFlags;
  buffer.allocation_=requirements.memoryRequirements.size;
  StartupScope startup(buffer.properties_&VK_MEMORY_PROPERTY_HOST_CACHED_BIT?
      "Allocate cached Vulkan staging memory":"Allocate coherent Vulkan staging fallback memory");
  VkMemoryDedicatedAllocateInfo dedicated_info{VK_STRUCTURE_TYPE_MEMORY_DEDICATED_ALLOCATE_INFO};
  dedicated_info.buffer=buffer.buffer_;
  VkMemoryAllocateInfo allocation{VK_STRUCTURE_TYPE_MEMORY_ALLOCATE_INFO};
  if (dedicated.requiresDedicatedAllocation) allocation.pNext=&dedicated_info;
  allocation.allocationSize=buffer.allocation_; allocation.memoryTypeIndex=type;
  ZERO_CHECK(check(vkAllocateMemory(buffer.device_,&allocation,nullptr,&buffer.memory_),"vkAllocateMemory staging"));
  ZERO_CHECK(check(vkBindBufferMemory(buffer.device_,buffer.buffer_,buffer.memory_,0),"vkBindBufferMemory staging"));
  // Map the whole allocation so an atom-rounded flush may include binding
  // padding past the logical SSBO. A partial final atom may end at allocation_.
  ZERO_CHECK(check(vkMapMemory(buffer.device_,buffer.memory_,0,VK_WHOLE_SIZE,0,&buffer.mapped_),"vkMapMemory staging"));
  startup.add({.buffer_bytes=bytes,.allocated_bytes=buffer.allocation_,.allocations=1});
  return buffer;
}
Status StagingBuffer::flush_written(VkDeviceSize offset,VkDeviceSize bytes) const {
  if (!mapped_ || offset>size_ || bytes>size_-offset) return failure("invalid staging write extent");
  if (!bytes || (properties_&VK_MEMORY_PROPERTY_HOST_COHERENT_BIT)) return {};
  ZERO_ASSIGN(range,detail::staging_flush_range(allocation_,atom_,offset,bytes));
  StartupScope startup("Flush cached staging writes");
  VkMappedMemoryRange flush{VK_STRUCTURE_TYPE_MAPPED_MEMORY_RANGE};
  flush.memory=memory_; flush.offset=range.offset; flush.size=range.size;
  return check(vkFlushMappedMemoryRanges(device_,1,&flush),"vkFlushMappedMemoryRanges staging");
}
StagingBuffer::~StagingBuffer() {
  if (mapped_) vkUnmapMemory(device_,memory_);
  if (buffer_) vkDestroyBuffer(device_,buffer_,nullptr);
  if (memory_) vkFreeMemory(device_,memory_,nullptr);
}
void StagingBuffer::swap(StagingBuffer& other) noexcept {
  using std::swap;
  swap(device_,other.device_); swap(buffer_,other.buffer_); swap(memory_,other.memory_); swap(mapped_,other.mapped_);
  swap(size_,other.size_); swap(allocation_,other.allocation_); swap(atom_,other.atom_); swap(properties_,other.properties_);
}
StagingBuffer::StagingBuffer(StagingBuffer&& other) noexcept { swap(other); }
StagingBuffer& StagingBuffer::operator=(StagingBuffer&& other) noexcept {
  if (this!=&other) { StagingBuffer previous(std::move(*this)); swap(other); }
  return *this;
}
}

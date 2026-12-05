#include "vk_buffer.hpp"
#include "startup_trace.hpp"
#include "vk_buffer_arena.hpp"
#include <cstring>
#include <limits>
#include <utility>

namespace zero {
namespace {
Status check(VkResult result, const char* operation) {
  if (result != VK_SUCCESS)
    return failure(std::string(operation)+" failed: "+std::to_string(result),ErrorCode::vulkan);
  return {};
}
constexpr VkMemoryPropertyFlags kHostMemory = VK_MEMORY_PROPERTY_HOST_VISIBLE_BIT | VK_MEMORY_PROPERTY_HOST_COHERENT_BIT;
}

Status validate_host_import_extent(VkDeviceSize available_bytes, VkDeviceSize required_bytes) {
  if (!required_bytes || required_bytes > available_bytes)
    return failure("host allocation does not cover the buffer memory requirements");
  return {};
}

Result<Buffer> Buffer::create(VkDeviceContext& ctx, VkDeviceSize size, VkBufferUsageFlags usage) {
  return allocate(ctx,size,usage,true);
}
Result<Buffer> Buffer::device_local(VkDeviceContext& ctx, VkDeviceSize size, VkBufferUsageFlags usage) {
  return allocate(ctx,size,usage,false);
}
Result<Buffer> Buffer::host_uncached(VkDeviceContext& ctx, VkDeviceSize size, VkBufferUsageFlags usage) {
  return allocate(ctx,size,usage,true,false);
}
Result<Buffer> Buffer::allocate(VkDeviceContext& ctx, VkDeviceSize size, VkBufferUsageFlags usage, bool mapped,bool cached) {
  ZERO_ASSIGN(buffer,deferred(ctx,size,usage));
  ZERO_CHECK(buffer.bind_memory(ctx,mapped,cached));
  buffer.pending_context_=nullptr;
  return buffer;
}
Result<Buffer> Buffer::deferred(VkDeviceContext& ctx, VkDeviceSize size, VkBufferUsageFlags usage) {
  if (!ctx.device() || !size || !usage) return failure("buffer requires an initialized device, nonzero size and usage");
  Buffer buffer;
  buffer.device_=ctx.device(); buffer.size_=size;
  VkBufferCreateInfo info{VK_STRUCTURE_TYPE_BUFFER_CREATE_INFO};
  info.size=size; info.usage=usage; info.sharingMode=VK_SHARING_MODE_EXCLUSIVE;
  ZERO_CHECK(check(vkCreateBuffer(buffer.device_,&info,nullptr,&buffer.buffer_),"vkCreateBuffer"));
  buffer.pending_context_=&ctx;
  return buffer;
}
Status Buffer::materialize() {
  if (!pending_context_) return {};
  auto result=bind_memory(*pending_context_,true);
  if (!result) { Buffer failed(std::move(*this)); return result; }
  pending_context_=nullptr;
  return {};
}
Status Buffer::bind_memory(VkDeviceContext& ctx, bool mapped, bool cached) {
  StartupScope startup(mapped?"Allocate coherent Vulkan buffer memory":"Allocate device-local weight memory");
  auto& buffer=*this;
  const auto size=size_;
  VkMemoryDedicatedRequirements dedicated{VK_STRUCTURE_TYPE_MEMORY_DEDICATED_REQUIREMENTS};
  VkMemoryRequirements2 requirements2{VK_STRUCTURE_TYPE_MEMORY_REQUIREMENTS_2,&dedicated};
  VkBufferMemoryRequirementsInfo2 query{VK_STRUCTURE_TYPE_BUFFER_MEMORY_REQUIREMENTS_INFO_2,nullptr,buffer.buffer_};
  vkGetBufferMemoryRequirements2(buffer.device_,&query,&requirements2);
  const auto& requirements=requirements2.memoryRequirements;
  auto* arena=mapped?BufferArena::current_:BufferArena::device_current_;
  // Arena blocks are cached memory.
  if (cached && arena && arena->ctx_.device()==ctx.device() && size<=arena->small_ &&
      !dedicated.requiresDedicatedAllocation) {
    ZERO_CHECK(arena->bind(buffer,requirements));
    startup.add({.buffer_bytes=size});
    return {};
  }
  const VkMemoryPropertyFlags flags=(mapped?kHostMemory:0u)|VK_MEMORY_PROPERTY_DEVICE_LOCAL_BIT;
  // Graph builders read auxiliary weights back on the CPU. Prefer cached UMA
  // memory so those reads do not serialize through a write-combined mapping.
  auto selected=ctx.memory_type(requirements.memoryTypeBits,flags|(mapped && cached?VK_MEMORY_PROPERTY_HOST_CACHED_BIT:0));
  if (!selected) selected=ctx.memory_type(requirements.memoryTypeBits,flags);
  if (!selected) return std::unexpected(std::move(selected.error()));
  const auto type=*selected;
  VkMemoryAllocateInfo allocation{VK_STRUCTURE_TYPE_MEMORY_ALLOCATE_INFO};
  VkMemoryDedicatedAllocateInfo dedicated_info{VK_STRUCTURE_TYPE_MEMORY_DEDICATED_ALLOCATE_INFO};
  if (dedicated.requiresDedicatedAllocation) { dedicated_info.buffer=buffer.buffer_; allocation.pNext=&dedicated_info; }
  allocation.allocationSize=requirements.size; allocation.memoryTypeIndex=type;
  ZERO_CHECK(check(vkAllocateMemory(buffer.device_,&allocation,nullptr,&buffer.memory_),"vkAllocateMemory"));
  ZERO_CHECK(check(vkBindBufferMemory(buffer.device_,buffer.buffer_,buffer.memory_,0),"vkBindBufferMemory"));
  if (mapped) ZERO_CHECK(check(vkMapMemory(buffer.device_,buffer.memory_,0,size,0,&buffer.mapped_),"vkMapMemory"));
  memory_flags_=ctx.memory_properties().memoryTypes[type].propertyFlags;
  startup.add({.buffer_bytes=size,.allocated_bytes=requirements.size,.allocations=1});
  return {};
}
Buffer::~Buffer() {
  if (mapped_ && !arena_memory_) vkUnmapMemory(device_,memory_);
  // Bound memory must outlive its buffer, including partially initialized owners.
  if (buffer_) vkDestroyBuffer(device_,buffer_,nullptr);
  if (memory_ && !arena_memory_) vkFreeMemory(device_,memory_,nullptr);
}
void Buffer::swap(Buffer& other) noexcept {
  using std::swap;
  swap(device_,other.device_); swap(buffer_,other.buffer_); swap(memory_,other.memory_);
  swap(mapped_,other.mapped_); swap(size_,other.size_);
  swap(arena_memory_,other.arena_memory_); swap(memory_offset_,other.memory_offset_);
  swap(pending_context_,other.pending_context_);
  swap(memory_flags_,other.memory_flags_);
}
Buffer::Buffer(Buffer&& other) noexcept { swap(other); }
Buffer& Buffer::operator=(Buffer&& other) noexcept {
  if (this != &other) { Buffer previous(std::move(*this)); swap(other); }
  return *this;
}
Status evict_cache(VkDeviceContext& ctx, Buffer& buffer) {
  if (!ctx.device() || !buffer.handle() || !buffer.mapped() || buffer.size()<sizeof(uint32_t))
    return failure("cache eviction requires a mapped buffer of at least four bytes");
  auto* data=static_cast<volatile uint32_t*>(buffer.mapped());
  for (VkDeviceSize i=0;i<=buffer.size()-sizeof(uint32_t);i+=64) {
    data[i/4]=data[i/4]^0x9e3779b9u;
    if (buffer.size()-i<=64) break;
  }
  return {};
}

Result<HostImportedBuffer> HostImportedBuffer::create(VkDeviceContext& ctx, void* pointer, VkDeviceSize size, bool allow_copy_fallback) {
  if (!ctx.device() || !size || size>std::numeric_limits<size_t>::max())
    return failure("host buffer requires an initialized device and a nonzero addressable size");
  HostImportedBuffer buffer;
  auto initialized=buffer.initialize(ctx,pointer,size,allow_copy_fallback);
  if (!initialized) {
    auto error=std::move(initialized.error());
    if (!buffer.fallback_reason_.empty()) error.message="host import failed ("+buffer.fallback_reason_+"); "+error.message;
    return std::unexpected(std::move(error));
  }
  return buffer;
}
Status HostImportedBuffer::initialize(VkDeviceContext& ctx, void* pointer, VkDeviceSize size, bool allow_copy_fallback) {
  device_=ctx.device(); size_=size;
  std::string import_error;
  if (!ctx.external_memory_host()) {
    import_error="VK_EXT_external_memory_host unavailable";
  } else if (!pointer) {
    import_error="host import pointer is empty";
  } else {
    VkPhysicalDeviceExternalMemoryHostPropertiesEXT host_props{
        VK_STRUCTURE_TYPE_PHYSICAL_DEVICE_EXTERNAL_MEMORY_HOST_PROPERTIES_EXT};
    VkPhysicalDeviceProperties2 props{VK_STRUCTURE_TYPE_PHYSICAL_DEVICE_PROPERTIES_2};
    props.pNext=&host_props;
    vkGetPhysicalDeviceProperties2(ctx.physical_device(),&props);
    min_alignment_=host_props.minImportedHostPointerAlignment;
    if (!min_alignment_ || reinterpret_cast<uintptr_t>(pointer)%min_alignment_ || size%min_alignment_) {
      import_error="host import pointer or size is not aligned";
    } else {
      VkExternalMemoryBufferCreateInfo external{VK_STRUCTURE_TYPE_EXTERNAL_MEMORY_BUFFER_CREATE_INFO};
      external.handleTypes=VK_EXTERNAL_MEMORY_HANDLE_TYPE_HOST_ALLOCATION_BIT_EXT;
      VkBufferCreateInfo info{VK_STRUCTURE_TYPE_BUFFER_CREATE_INFO};
      info.pNext=&external; info.size=size; info.usage=VK_BUFFER_USAGE_STORAGE_BUFFER_BIT;
      info.sharingMode=VK_SHARING_MODE_EXCLUSIVE;
      VkResult result=vkCreateBuffer(device_,&info,nullptr,&buffer_);
      if (result!=VK_SUCCESS) {
        import_error="vkCreateBuffer host import failed: "+std::to_string(result);
      } else {
        VkMemoryRequirements requirements{};
        vkGetBufferMemoryRequirements(device_,buffer_,&requirements);
        auto get_props=reinterpret_cast<PFN_vkGetMemoryHostPointerPropertiesEXT>(
            vkGetDeviceProcAddr(device_,"vkGetMemoryHostPointerPropertiesEXT"));
        VkMemoryHostPointerPropertiesEXT host_memory{VK_STRUCTURE_TYPE_MEMORY_HOST_POINTER_PROPERTIES_EXT};
        if (const auto extent = validate_host_import_extent(size, requirements.size); !extent) {
          import_error = extent.error().message;
        } else if (!get_props) {
          import_error="vkGetMemoryHostPointerPropertiesEXT unavailable";
        } else if ((result=get_props(device_,VK_EXTERNAL_MEMORY_HANDLE_TYPE_HOST_ALLOCATION_BIT_EXT,
                                     pointer,&host_memory))!=VK_SUCCESS) {
          import_error="host pointer properties query failed: "+std::to_string(result);
        } else {
          auto type=ctx.memory_type(requirements.memoryTypeBits & host_memory.memoryTypeBits,0);
          if (!type) {
            import_error=type.error().message;
          } else {
            VkImportMemoryHostPointerInfoEXT import_info{VK_STRUCTURE_TYPE_IMPORT_MEMORY_HOST_POINTER_INFO_EXT};
            import_info.handleType=VK_EXTERNAL_MEMORY_HANDLE_TYPE_HOST_ALLOCATION_BIT_EXT;
            import_info.pHostPointer=pointer;
            VkMemoryAllocateInfo allocation{VK_STRUCTURE_TYPE_MEMORY_ALLOCATE_INFO};
            allocation.pNext=&import_info; allocation.allocationSize=requirements.size; allocation.memoryTypeIndex=*type;
            result=vkAllocateMemory(device_,&allocation,nullptr,&memory_);
            if (result==VK_SUCCESS) result=vkBindBufferMemory(device_,buffer_,memory_,0);
            if (result==VK_SUCCESS) { imported_=true; return {}; }
            import_error="host memory import failed: "+std::to_string(result)+
                " bytes="+std::to_string(requirements.size)+" req_bits="+std::to_string(requirements.memoryTypeBits)+
                " host_bits="+std::to_string(host_memory.memoryTypeBits);
          }
        }
      }
    }
  }
  release();
  // Host import is optional. Preserve the source mapping and copy to a coherent
  // SSBO on failure; a null source still produces an ordinary uninitialized buffer.
  fallback_reason_=std::move(import_error);
  if (!allow_copy_fallback) return failure(fallback_reason_,ErrorCode::unsupported);
  VkBufferCreateInfo info{VK_STRUCTURE_TYPE_BUFFER_CREATE_INFO};
  info.size=size; info.usage=VK_BUFFER_USAGE_STORAGE_BUFFER_BIT; info.sharingMode=VK_SHARING_MODE_EXCLUSIVE;
  ZERO_CHECK(check(vkCreateBuffer(device_,&info,nullptr,&buffer_),"vkCreateBuffer fallback"));
  VkMemoryRequirements requirements{};
  vkGetBufferMemoryRequirements(device_,buffer_,&requirements);
  auto type=ctx.memory_type(requirements.memoryTypeBits,kHostMemory | VK_MEMORY_PROPERTY_DEVICE_LOCAL_BIT);
  if (!type) type=ctx.memory_type(requirements.memoryTypeBits,kHostMemory);
  if (!type) return std::unexpected(std::move(type.error()));
  VkMemoryAllocateInfo allocation{VK_STRUCTURE_TYPE_MEMORY_ALLOCATE_INFO};
  allocation.allocationSize=requirements.size; allocation.memoryTypeIndex=*type;
  ZERO_CHECK(check(vkAllocateMemory(device_,&allocation,nullptr,&memory_),"vkAllocateMemory fallback"));
  ZERO_CHECK(check(vkBindBufferMemory(device_,buffer_,memory_,0),"vkBindBufferMemory fallback"));
  ZERO_CHECK(check(vkMapMemory(device_,memory_,0,size,0,&mapped_),"vkMapMemory fallback"));
  if (pointer) std::memcpy(mapped_,pointer,static_cast<size_t>(size));
  return {};
}
void HostImportedBuffer::release() noexcept {
  if (mapped_) vkUnmapMemory(device_,memory_);
  if (buffer_) vkDestroyBuffer(device_,buffer_,nullptr);
  if (memory_) vkFreeMemory(device_,memory_,nullptr);
  mapped_=nullptr; buffer_={}; memory_={}; imported_=false;
}
HostImportedBuffer::~HostImportedBuffer() { release(); }
void HostImportedBuffer::swap(HostImportedBuffer& other) noexcept {
  using std::swap;
  swap(device_,other.device_); swap(buffer_,other.buffer_); swap(memory_,other.memory_);
  swap(mapped_,other.mapped_); swap(size_,other.size_); swap(min_alignment_,other.min_alignment_);
  swap(imported_,other.imported_); swap(fallback_reason_,other.fallback_reason_);
}
HostImportedBuffer::HostImportedBuffer(HostImportedBuffer&& other) noexcept { swap(other); }
HostImportedBuffer& HostImportedBuffer::operator=(HostImportedBuffer&& other) noexcept {
  if (this!=&other) { HostImportedBuffer previous(std::move(*this)); swap(other); }
  return *this;
}
}

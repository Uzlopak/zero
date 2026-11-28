#include "vk_buffer.hpp"
#include <cstring>
#include <stdexcept>
#include <algorithm>
#include <string>

namespace zero {
Buffer::Buffer(VkDeviceContext& c, VkDeviceSize n, VkBufferUsageFlags usage):ctx_(&c),size_(n) {
  if (!n) throw std::invalid_argument("zero-sized Vulkan buffer");
  VkBufferCreateInfo bi{VK_STRUCTURE_TYPE_BUFFER_CREATE_INFO}; bi.size=n; bi.usage=usage; bi.sharingMode=VK_SHARING_MODE_EXCLUSIVE;
  if (vkCreateBuffer(c.device(),&bi,nullptr,&buffer_)!=VK_SUCCESS) throw std::runtime_error("vkCreateBuffer failed");
  VkMemoryRequirements req{}; vkGetBufferMemoryRequirements(c.device(),buffer_,&req);
  uint32_t type=c.memory_type(req.memoryTypeBits,VK_MEMORY_PROPERTY_HOST_VISIBLE_BIT|VK_MEMORY_PROPERTY_HOST_COHERENT_BIT|VK_MEMORY_PROPERTY_DEVICE_LOCAL_BIT);
  VkMemoryAllocateInfo ai{VK_STRUCTURE_TYPE_MEMORY_ALLOCATE_INFO}; ai.allocationSize=req.size; ai.memoryTypeIndex=type;
  if (vkAllocateMemory(c.device(),&ai,nullptr,&memory_)!=VK_SUCCESS) { vkDestroyBuffer(c.device(),buffer_,nullptr); throw std::runtime_error("vkAllocateMemory failed"); }
  if (vkBindBufferMemory(c.device(),buffer_,memory_,0)!=VK_SUCCESS || vkMapMemory(c.device(),memory_,0,n,0,&mapped_)!=VK_SUCCESS) { vkFreeMemory(c.device(),memory_,nullptr); vkDestroyBuffer(c.device(),buffer_,nullptr); throw std::runtime_error("Vulkan buffer bind/map failed"); }
}
Buffer::~Buffer(){ if(!ctx_) return; vkUnmapMemory(ctx_->device(),memory_); vkFreeMemory(ctx_->device(),memory_,nullptr); vkDestroyBuffer(ctx_->device(),buffer_,nullptr); }
Buffer::Buffer(Buffer&& o) noexcept :ctx_(o.ctx_),buffer_(o.buffer_),memory_(o.memory_),mapped_(o.mapped_),size_(o.size_){o.ctx_=nullptr;o.buffer_={};o.memory_={};o.mapped_=nullptr;o.size_=0;}
Buffer& Buffer::operator=(Buffer&& o) noexcept { if(this!=&o){this->~Buffer();ctx_=o.ctx_;buffer_=o.buffer_;memory_=o.memory_;mapped_=o.mapped_;size_=o.size_;o.ctx_=nullptr;o.buffer_={};o.memory_={};o.mapped_=nullptr;o.size_=0;} return *this; }
void evict_cache(VkDeviceContext&, Buffer& b) { auto* p=static_cast<volatile uint32_t*>(b.mapped()); for(VkDeviceSize i=0;i+4<=b.size();i+=64) p[i/4] ^= 0x9e3779b9u; }

HostImportedBuffer::HostImportedBuffer(VkDeviceContext& c, void* pointer, VkDeviceSize size):ctx_(&c),size_(size){
  std::string import_error;
  if (!c.external_memory_host()) {
    import_error = "VK_EXT_external_memory_host unavailable";
  } else if (!pointer || !size) {
    import_error = "host import pointer or size is empty";
  } else {
    VkPhysicalDeviceExternalMemoryHostPropertiesEXT host_props{
        VK_STRUCTURE_TYPE_PHYSICAL_DEVICE_EXTERNAL_MEMORY_HOST_PROPERTIES_EXT};
    VkPhysicalDeviceProperties2 props{VK_STRUCTURE_TYPE_PHYSICAL_DEVICE_PROPERTIES_2};
    props.pNext = &host_props;
    vkGetPhysicalDeviceProperties2(c.physical_device(), &props);
    min_alignment_ = host_props.minImportedHostPointerAlignment;
    if (!min_alignment_ || reinterpret_cast<uintptr_t>(pointer) % min_alignment_ != 0 ||
        size % min_alignment_ != 0) {
      import_error = "host import pointer or size is not aligned";
    } else {
      VkExternalMemoryBufferCreateInfo external{
          VK_STRUCTURE_TYPE_EXTERNAL_MEMORY_BUFFER_CREATE_INFO};
      external.handleTypes = VK_EXTERNAL_MEMORY_HANDLE_TYPE_HOST_ALLOCATION_BIT_EXT;
      VkBufferCreateInfo bi{VK_STRUCTURE_TYPE_BUFFER_CREATE_INFO};
      bi.pNext = &external; bi.size = size; bi.usage = VK_BUFFER_USAGE_STORAGE_BUFFER_BIT;
      bi.sharingMode = VK_SHARING_MODE_EXCLUSIVE;
      VkResult result = vkCreateBuffer(c.device(), &bi, nullptr, &buffer_);
      if (result != VK_SUCCESS) {
        import_error = "vkCreateBuffer host import failed result=" +
                       std::to_string(static_cast<int>(result));
      } else {
        VkMemoryRequirements req{};
        vkGetBufferMemoryRequirements(c.device(), buffer_, &req);
        auto get_props = reinterpret_cast<PFN_vkGetMemoryHostPointerPropertiesEXT>(
            vkGetDeviceProcAddr(c.device(), "vkGetMemoryHostPointerPropertiesEXT"));
        VkMemoryHostPointerPropertiesEXT host_memory{
            VK_STRUCTURE_TYPE_MEMORY_HOST_POINTER_PROPERTIES_EXT};
        if (!get_props) {
          import_error = "vkGetMemoryHostPointerPropertiesEXT unavailable";
        } else if (get_props(c.device(), VK_EXTERNAL_MEMORY_HANDLE_TYPE_HOST_ALLOCATION_BIT_EXT,
                              pointer, &host_memory) != VK_SUCCESS) {
          import_error = "host pointer properties query failed";
        } else {
          uint32_t bits = req.memoryTypeBits & host_memory.memoryTypeBits;
          try {
            uint32_t type = c.memory_type(bits, 0);
            VkImportMemoryHostPointerInfoEXT import_info{
                VK_STRUCTURE_TYPE_IMPORT_MEMORY_HOST_POINTER_INFO_EXT};
            import_info.handleType = VK_EXTERNAL_MEMORY_HANDLE_TYPE_HOST_ALLOCATION_BIT_EXT;
            import_info.pHostPointer = pointer;
            VkMemoryAllocateInfo ai{VK_STRUCTURE_TYPE_MEMORY_ALLOCATE_INFO};
            ai.pNext = &import_info; ai.allocationSize = req.size; ai.memoryTypeIndex = type;
            result = vkAllocateMemory(c.device(), &ai, nullptr, &memory_);
            if (result == VK_SUCCESS) result = vkBindBufferMemory(c.device(), buffer_, memory_, 0);
            if (result == VK_SUCCESS) {
              imported_ = true;
              return;
            }
            import_error = "host memory import failed result=" +
                           std::to_string(static_cast<int>(result)) +
                           " bytes=" + std::to_string(req.size) +
                           " req_bits=" + std::to_string(req.memoryTypeBits) +
                           " host_bits=" + std::to_string(host_memory.memoryTypeBits);
          } catch (const std::exception& e) {
            import_error = e.what();
          }
        }
      }
    }
  }

  if (memory_) { vkFreeMemory(c.device(), memory_, nullptr); memory_ = {}; }
  if (buffer_) { vkDestroyBuffer(c.device(), buffer_, nullptr); buffer_ = {}; }
  // The import extension is optional on Mesa/Xe. Keep the file mapping as the
  // source of truth, but provide a normal coherent SSBO when host import fails.
  VkBufferCreateInfo bi{VK_STRUCTURE_TYPE_BUFFER_CREATE_INFO};
  bi.size = size; bi.usage = VK_BUFFER_USAGE_STORAGE_BUFFER_BIT;
  bi.sharingMode = VK_SHARING_MODE_EXCLUSIVE;
  if (vkCreateBuffer(c.device(), &bi, nullptr, &buffer_) != VK_SUCCESS)
    throw std::runtime_error("host import failed (" + import_error + ") and fallback buffer creation failed");
  VkMemoryRequirements req{}; vkGetBufferMemoryRequirements(c.device(), buffer_, &req);
  try {
    uint32_t type = 0;
    try {
      type = c.memory_type(req.memoryTypeBits, VK_MEMORY_PROPERTY_HOST_VISIBLE_BIT |
                           VK_MEMORY_PROPERTY_HOST_COHERENT_BIT | VK_MEMORY_PROPERTY_DEVICE_LOCAL_BIT);
    } catch (const std::exception&) {
      // Unified-memory devices commonly expose this exact combination; keep
      // the fallback usable on devices that split host-visible and local heaps.
      type = c.memory_type(req.memoryTypeBits, VK_MEMORY_PROPERTY_HOST_VISIBLE_BIT |
                           VK_MEMORY_PROPERTY_HOST_COHERENT_BIT);
    }
    VkMemoryAllocateInfo ai{VK_STRUCTURE_TYPE_MEMORY_ALLOCATE_INFO};
    ai.allocationSize = req.size; ai.memoryTypeIndex = type;
    if (vkAllocateMemory(c.device(), &ai, nullptr, &memory_) != VK_SUCCESS)
      throw std::runtime_error("vkAllocateMemory fallback failed");
    if (vkBindBufferMemory(c.device(), buffer_, memory_, 0) != VK_SUCCESS ||
        vkMapMemory(c.device(), memory_, 0, size, 0, &mapped_) != VK_SUCCESS)
      throw std::runtime_error("fallback buffer bind/map failed");
    if (pointer && size) std::memcpy(mapped_, pointer, static_cast<size_t>(size));
    fallback_reason_ = import_error;
  } catch (...) {
    if (memory_) vkFreeMemory(c.device(), memory_, nullptr);
    memory_ = {};
    vkDestroyBuffer(c.device(), buffer_, nullptr);
    buffer_ = {};
    throw;
  }
}
HostImportedBuffer::~HostImportedBuffer(){if(!ctx_)return;if(mapped_)vkUnmapMemory(ctx_->device(),memory_);if(memory_)vkFreeMemory(ctx_->device(),memory_,nullptr);if(buffer_)vkDestroyBuffer(ctx_->device(),buffer_,nullptr);}
HostImportedBuffer::HostImportedBuffer(HostImportedBuffer&& o)noexcept:ctx_(o.ctx_),buffer_(o.buffer_),memory_(o.memory_),mapped_(o.mapped_),size_(o.size_),min_alignment_(o.min_alignment_),imported_(o.imported_),fallback_reason_(std::move(o.fallback_reason_)){o.ctx_=nullptr;o.buffer_={};o.memory_={};o.mapped_=nullptr;}
HostImportedBuffer& HostImportedBuffer::operator=(HostImportedBuffer&& o)noexcept{if(this!=&o){this->~HostImportedBuffer();ctx_=o.ctx_;buffer_=o.buffer_;memory_=o.memory_;mapped_=o.mapped_;size_=o.size_;min_alignment_=o.min_alignment_;imported_=o.imported_;fallback_reason_=std::move(o.fallback_reason_);o.ctx_=nullptr;o.buffer_={};o.memory_={};o.mapped_=nullptr;}return *this;}
}

#include "vk_buffer.hpp"
#include <cstring>
#include <stdexcept>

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
}

#pragma once
#include "vk_device.hpp"
#include <cstddef>
#include <cstdint>

namespace zero {
class Buffer {
 public:
  Buffer() = default;
  Buffer(VkDeviceContext& ctx, VkDeviceSize size, VkBufferUsageFlags usage);
  ~Buffer();
  Buffer(const Buffer&) = delete; Buffer& operator=(const Buffer&) = delete;
  Buffer(Buffer&&) noexcept; Buffer& operator=(Buffer&&) noexcept;
  void* mapped() const { return mapped_; }
  VkBuffer handle() const { return buffer_; }
  VkDeviceSize size() const { return size_; }
  template<class T> T* data() const { return static_cast<T*>(mapped_); }
 private:
  VkDeviceContext* ctx_{}; VkBuffer buffer_{}; VkDeviceMemory memory_{}; void* mapped_{}; VkDeviceSize size_{};
};
void evict_cache(VkDeviceContext& ctx, Buffer& buffer);

class HostImportedBuffer {
 public:
  HostImportedBuffer() = default;
  HostImportedBuffer(VkDeviceContext& ctx, void* host_pointer, VkDeviceSize size);
  ~HostImportedBuffer();
  HostImportedBuffer(const HostImportedBuffer&) = delete; HostImportedBuffer& operator=(const HostImportedBuffer&) = delete;
  HostImportedBuffer(HostImportedBuffer&&) noexcept; HostImportedBuffer& operator=(HostImportedBuffer&&) noexcept;
  VkBuffer handle() const { return buffer_; }
  VkDeviceSize size() const { return size_; }
  VkDeviceSize min_alignment() const { return min_alignment_; }
 private:
  VkDeviceContext* ctx_{}; VkBuffer buffer_{}; VkDeviceMemory memory_{}; VkDeviceSize size_{}; VkDeviceSize min_alignment_{};
};
}


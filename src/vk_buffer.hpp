#pragma once
#include "vk_device.hpp"
#include <cstddef>
#include <cstdint>
#include <string>

namespace zero {
class Buffer {
 public:
  Buffer() = default;
  [[nodiscard]] static Result<Buffer> create(VkDeviceContext& ctx, VkDeviceSize size, VkBufferUsageFlags usage);
  ~Buffer();
  Buffer(const Buffer&) = delete; Buffer& operator=(const Buffer&) = delete;
  Buffer(Buffer&&) noexcept; Buffer& operator=(Buffer&&) noexcept;
  void* mapped() const { return mapped_; }
  VkBuffer handle() const { return buffer_; }
  VkDeviceSize size() const { return size_; }
  template<class T> T* data() const { return static_cast<T*>(mapped_); }
 private:
  void swap(Buffer&) noexcept;
  VkDevice device_{}; VkBuffer buffer_{}; VkDeviceMemory memory_{}; void* mapped_{}; VkDeviceSize size_{};
};
[[nodiscard]] Status evict_cache(VkDeviceContext& ctx, Buffer& buffer);

class HostImportedBuffer {
 public:
  HostImportedBuffer() = default;
  [[nodiscard]] static Result<HostImportedBuffer> create(VkDeviceContext& ctx, void* host_pointer, VkDeviceSize size);
  ~HostImportedBuffer();
  HostImportedBuffer(const HostImportedBuffer&) = delete; HostImportedBuffer& operator=(const HostImportedBuffer&) = delete;
  HostImportedBuffer(HostImportedBuffer&&) noexcept; HostImportedBuffer& operator=(HostImportedBuffer&&) noexcept;
  VkBuffer handle() const { return buffer_; }
  VkDeviceSize size() const { return size_; }
  VkDeviceSize min_alignment() const { return min_alignment_; }
  bool imported() const { return imported_; }
  const std::string& fallback_reason() const { return fallback_reason_; }
 private:
  [[nodiscard]] Status initialize(VkDeviceContext&, void*, VkDeviceSize);
  void swap(HostImportedBuffer&) noexcept;
  void release() noexcept;
  VkDevice device_{}; VkBuffer buffer_{}; VkDeviceMemory memory_{}; void* mapped_{};
  VkDeviceSize size_{}; VkDeviceSize min_alignment_{}; bool imported_{}; std::string fallback_reason_;
};
}


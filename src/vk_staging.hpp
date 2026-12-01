#pragma once
#include "vk_device.hpp"

namespace zero {
namespace detail {
struct MappedWriteRange { VkDeviceSize offset,size; };
[[nodiscard]] Result<uint32_t> staging_memory_type(const VkPhysicalDeviceMemoryProperties&,uint32_t bits);
[[nodiscard]] Result<MappedWriteRange> staging_flush_range(VkDeviceSize allocation,VkDeviceSize atom,
    VkDeviceSize offset,VkDeviceSize bytes);
}
// Dedicated, persistently mapped input storage. CPU writers must retire before
// flush_written(), and the consuming GPU fence must complete before slot reuse.
class StagingBuffer {
 public:
  StagingBuffer()=default;
  [[nodiscard]] static Result<StagingBuffer> create(VkDeviceContext&,VkDeviceSize bytes);
  ~StagingBuffer();
  StagingBuffer(const StagingBuffer&)=delete;
  StagingBuffer& operator=(const StagingBuffer&)=delete;
  StagingBuffer(StagingBuffer&&) noexcept;
  StagingBuffer& operator=(StagingBuffer&&) noexcept;
  VkBuffer handle() const { return buffer_; }
  void* mapped() const { return mapped_; }
  VkDeviceSize size() const { return size_; }
  VkMemoryPropertyFlags properties() const { return properties_; }
  template<class T> T* data() const { return static_cast<T*>(mapped_); }
  [[nodiscard]] Status flush_written(VkDeviceSize offset,VkDeviceSize bytes) const;
 private:
  void swap(StagingBuffer&) noexcept;
  VkDevice device_{};
  VkBuffer buffer_{};
  VkDeviceMemory memory_{};
  void* mapped_{};
  VkDeviceSize size_{},allocation_{},atom_{};
  VkMemoryPropertyFlags properties_{};
};
}

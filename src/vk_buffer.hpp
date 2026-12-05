#pragma once
#include "vk_device.hpp"
#include <cstddef>
#include <cstdint>
#include <string>
#include <memory>

namespace zero {
class BufferArena;
struct ArenaMemory;
class Buffer {
 public:
  Buffer() = default;
  [[nodiscard]] static Result<Buffer> create(VkDeviceContext& ctx, VkDeviceSize size, VkBufferUsageFlags usage);
  [[nodiscard]] static Result<Buffer> device_local(VkDeviceContext&, VkDeviceSize, VkBufferUsageFlags);
  // Mapped like create(), but prefers uncached memory: for GPU-owned state whose
  // bulk writes would otherwise pay for CPU-cache coherency. CPU reads are slow.
  [[nodiscard]] static Result<Buffer> host_uncached(VkDeviceContext&, VkDeviceSize, VkBufferUsageFlags);
  // Graph planning needs handles and sizes before it knows which owners survive.
  // The context must outlive materialize(); descriptors are written afterward.
  [[nodiscard]] static Result<Buffer> deferred(VkDeviceContext&, VkDeviceSize, VkBufferUsageFlags);
  [[nodiscard]] Status materialize();
  ~Buffer();
  Buffer(const Buffer&) = delete; Buffer& operator=(const Buffer&) = delete;
  Buffer(Buffer&&) noexcept; Buffer& operator=(Buffer&&) noexcept;
  void* mapped() const { return mapped_; }
  VkBuffer handle() const { return buffer_; }
  VkDeviceSize size() const { return size_; }
  bool pooled() const { return bool(arena_memory_); }
  VkDeviceSize memory_offset() const { return memory_offset_; }
  // Flags of a dedicated allocation; zero for pooled or unbound buffers.
  VkMemoryPropertyFlags memory_flags() const { return memory_flags_; }
  template<class T> T* data() const { return static_cast<T*>(mapped_); }
 private:
  friend class BufferArena;
  [[nodiscard]] static Result<Buffer> allocate(VkDeviceContext&, VkDeviceSize, VkBufferUsageFlags, bool mapped, bool cached=true);
  [[nodiscard]] Status bind_memory(VkDeviceContext&, bool mapped, bool cached=true);
  void swap(Buffer&) noexcept;
  VkDevice device_{}; VkBuffer buffer_{}; VkDeviceMemory memory_{}; void* mapped_{}; VkDeviceSize size_{};
  std::shared_ptr<ArenaMemory> arena_memory_;
  VkMemoryPropertyFlags memory_flags_{};
  VkDeviceSize memory_offset_{};
  VkDeviceContext* pending_context_{};
};
[[nodiscard]] Status evict_cache(VkDeviceContext& ctx, Buffer& buffer);
[[nodiscard]] Status validate_host_import_extent(VkDeviceSize available_bytes, VkDeviceSize required_bytes);

class HostImportedBuffer {
 public:
  HostImportedBuffer() = default;
  [[nodiscard]] static Result<HostImportedBuffer> create(VkDeviceContext& ctx, void* host_pointer, VkDeviceSize size,
                                                        bool allow_copy_fallback = true);
  ~HostImportedBuffer();
  HostImportedBuffer(const HostImportedBuffer&) = delete; HostImportedBuffer& operator=(const HostImportedBuffer&) = delete;
  HostImportedBuffer(HostImportedBuffer&&) noexcept; HostImportedBuffer& operator=(HostImportedBuffer&&) noexcept;
  VkBuffer handle() const { return buffer_; }
  VkDeviceSize size() const { return size_; }
  VkDeviceSize min_alignment() const { return min_alignment_; }
  bool imported() const { return imported_; }
  const std::string& fallback_reason() const { return fallback_reason_; }
 private:
  [[nodiscard]] Status initialize(VkDeviceContext&, void*, VkDeviceSize, bool);
  void swap(HostImportedBuffer&) noexcept;
  void release() noexcept;
  VkDevice device_{}; VkBuffer buffer_{}; VkDeviceMemory memory_{}; void* mapped_{};
  VkDeviceSize size_{}; VkDeviceSize min_alignment_{}; bool imported_{}; std::string fallback_reason_;
};
}


#pragma once
#include "ze/buffer.hpp"
#include <memory>
#include <vector>

namespace zero {
// For tests: device memory across a 4 GiB address boundary, where a kernel that adds 32-bit offsets without the
// carry goes wrong. The driver places a buffer there only now and then. The same amount of memory is mapped 4 GiB
// below and above, so a lost carry lands in this allocation and not in unmapped memory, which would reset the GPU.
class ZeBoundaryMemory {
 public:
  // Bytes `below` of the buffer lie before the boundary: a multiple of 256, less than `bytes`. Zero-filled.
  [[nodiscard]] static Result<std::unique_ptr<ZeBoundaryMemory>> create(ZeContext&,size_t bytes,size_t below);
  // The middle of a buffer, aligned as ZeArena aligns its views; 0 if it is too small to be split.
  static constexpr size_t middle(size_t bytes) { return bytes/2/256*256; }
  ~ZeBoundaryMemory();
  ZeBoundaryMemory(const ZeBoundaryMemory&)=delete;
  ZeBoundaryMemory& operator=(const ZeBoundaryMemory&)=delete;
  const ZeBuffer& buffer() const { return buffer_; }
 private:
  explicit ZeBoundaryMemory(ZeContext& context):context_(context) {}
  struct Page { char* address; size_t bytes; ze_physical_mem_handle_t handle; };
  ZeContext& context_;
  ZeBuffer buffer_;
  void* reserved_=nullptr;
  size_t reserved_bytes_=0;
  std::vector<Page> pages_;
};
}

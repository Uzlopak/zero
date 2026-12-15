#pragma once
#include "ze/buffer.hpp"
#include <memory>
#include <vector>

namespace zero {
// Device-only virtual range. Grow between completed GPU calls, never while a graph uses it.
// The context outlives this owner; buffer addresses stay fixed as physical pages are added.
class ZePagedMemory {
 public:
  [[nodiscard]] static Result<std::unique_ptr<ZePagedMemory>> create(ZeContext&,size_t bytes);
  ~ZePagedMemory();
  ZePagedMemory(const ZePagedMemory&)=delete;
  ZePagedMemory& operator=(const ZePagedMemory&)=delete;
  [[nodiscard]] Status commit(size_t bytes);
  const ZeBuffer& buffer() const { return buffer_; }
  size_t committed() const { return committed_; }
 private:
  explicit ZePagedMemory(ZeContext& ctx):context_(ctx) {}
  struct Page { size_t offset,bytes; ze_physical_mem_handle_t handle; };
  ZeContext& context_;
  ZeBuffer buffer_;
  size_t reserved_=0,granule_=0,committed_=0;
  std::vector<Page> pages_;
};
}

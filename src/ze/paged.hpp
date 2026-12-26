#pragma once
#include "core/memory.hpp"
#include "ze/buffer.hpp"
#include <memory>
#include <vector>
#include <sys/uio.h>

namespace zero {
class ZeDmaPage;
// Device virtual range with optional DMA-BUF CPU aliases. Grow between completed GPU calls, never while a graph uses it.
// The context outlives this owner; buffer addresses stay fixed as physical pages are added.
class ZePagedMemory {
 public:
  [[nodiscard]] static Result<std::unique_ptr<ZePagedMemory>> create(ZeContext&,size_t bytes,bool exportable=false);
  [[nodiscard]] static Result<std::unique_ptr<ZePagedMemory>> sequence(ZeContext&,size_t bytes);
  ~ZePagedMemory();
  ZePagedMemory(const ZePagedMemory&)=delete;
  ZePagedMemory& operator=(const ZePagedMemory&)=delete;
  [[nodiscard]] Status commit(size_t bytes) { return grow(bytes,true); }
  // For weights that are completely overwritten before use. Back just the
  // requested prefix rounded up to a device page, without submitting a fill.
  [[nodiscard]] Status commit_unfilled(size_t bytes) { return grow(bytes,false); }
  // Release complete trailing mappings. Call only when no GPU work uses the range.
  [[nodiscard]] Status trim(size_t keep);
  size_t page_size() const { return page_size_; }
  size_t commit_granule() const { return granule_; }
  size_t reserved_bytes() const { return reserved_; }
  static constexpr uint64_t minimum_free_bytes=minimum_sequence_free_bytes;
  const ZeBuffer& buffer() const { return buffer_; }
  size_t committed() const { return committed_; }
  // Where the last mapping starts; trim(that) releases it alone. 0 with one mapping or none.
  size_t last_mapping_offset() const { return pages_.empty()?0:pages_.back().offset; }
  size_t first_mapping_bytes() const { return pages_.empty()?0:pages_.front().bytes; }
 private:
  [[nodiscard]] static Result<std::unique_ptr<ZePagedMemory>> reserve(ZeContext&,size_t,bool,size_t page);
  [[nodiscard]] Status grow(size_t bytes,bool clear);
  explicit ZePagedMemory(ZeContext& ctx):context_(ctx) {}
  friend class ZeDmaWrites;
  bool exportable_=false;
  struct Page {
    size_t offset,bytes;
    ze_physical_mem_handle_t handle;
    std::shared_ptr<ZeDmaPage> dma;
  };
  ZeContext& context_;
  ZeBuffer buffer_;
  size_t reserved_=0,page_size_=0,granule_=0,committed_=0;
  std::vector<Page> pages_;
};

// One host write epoch between GPU barriers. Keep all mappings alive and
// unchanged until finish(), including while parallel reads drain.
class ZeDmaWrites {
 public:
  ZeDmaWrites()=default;
  ~ZeDmaWrites();
  ZeDmaWrites(const ZeDmaWrites&)=delete;
  ZeDmaWrites& operator=(const ZeDmaWrites&)=delete;
  [[nodiscard]] Status append(ZePagedMemory&,size_t offset,size_t size,std::vector<iovec>&);
  [[nodiscard]] Status finish();
 private:
  std::vector<ZeDmaPage*> active_;
};
}

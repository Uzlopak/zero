#pragma once
// Device memory handed out as views into allocations whose sizes are whole multiples of 2 MiB. The
// driver maps those with 2 MiB pages; a buffer of any other size gets small pages, and a kernel
// streaming it keeps missing the GPU's address translation cache: on Arc 140T a 1.7 MB matrix
// read at 26 GB/s in a buffer of its own size and at 66 GB/s in a 2 MiB one.
#include "ze/buffer.hpp"

#include <deque>
#include <utility>

namespace zero {
class ZeArena {
 public:
  static constexpr size_t page=size_t(2)<<20;
  // Blocks are `block` bytes, rounded up to whole pages; a larger request gets a block of its own.
  // Zero selects one page. Only device and device_unfilled are accepted; no memory is allocated yet.
  [[nodiscard]] static Result<ZeArena> create(ZeContext&, size_t block = size_t(64) << 20,
                                              ZeMemory memory = ZeMemory::device);
  ZeArena(const ZeArena&) = delete;
  ZeArena& operator=(const ZeArena&) = delete;
  ZeArena& operator=(ZeArena&&) = delete;
  // A moved-from arena holds nothing and may be reused with the same configuration.
  ZeArena(ZeArena&& other) noexcept
      : context_(other.context_), block_(other.block_), memory_(other.memory_), reserved_(std::exchange(other.reserved_,0)),
        blocks_(std::move(other.blocks_)) { other.blocks_.clear(); }
  // A 256-byte aligned view of `bytes`, first fit. Fresh device blocks start zeroed.
  [[nodiscard]] Result<ZeBuffer> take(size_t bytes);
  // Start an overlapping layout for mutually exclusive recordings. Old
  // bindings stay valid. Each recording must overwrite scratch before use.
  void rewind_scratch() { for (auto& block:blocks_) block.used=0; }
  // Bytes allocated from the driver.
  size_t reserved() const { return reserved_; }

 private:
  ZeArena(ZeContext& context, size_t block, ZeMemory memory)
      : context_(context), block_(block), memory_(memory) {}
  struct Block {
    ZeBuffer memory;
    size_t used=0;
  };
  ZeContext& context_;
  size_t block_;
  ZeMemory memory_;
  size_t reserved_=0;
  std::deque<Block> blocks_;
};
}

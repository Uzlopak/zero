#pragma once
// Device memory handed out as views into allocations whose sizes are whole multiples of 2 MiB. The
// driver maps those with 2 MiB pages; a buffer of any other size gets small pages, and a kernel
// streaming it keeps missing the GPU's address translation cache: on Arc 140T a 1.7 MB matrix
// read at 26 GB/s in a buffer of its own size and at 66 GB/s in a 2 MiB one.
#include "ze/ze_buffer.hpp"

#include <deque>

namespace zero {
class ZeArena {
 public:
  // Blocks are `block` bytes (a multiple of 2 MiB); a larger request gets a block of its own.
  explicit ZeArena(ZeContext& context, size_t block = size_t(64) << 20) : context_(context), block_(block) {}
  // A zero-filled, 256-byte aligned view of `bytes`, first fit. Valid while the arena lives.
  [[nodiscard]] Result<ZeBuffer> take(size_t bytes);
  // Bytes allocated from the driver.
  size_t reserved() const { return reserved_; }

 private:
  struct Block {
    ZeBuffer memory;
    size_t used=0;
  };
  ZeContext& context_;
  size_t block_, reserved_=0;
  std::deque<Block> blocks_;
};
}

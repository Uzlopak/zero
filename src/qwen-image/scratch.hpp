#pragma once
// Device memory for activations, assigned while a batch is recorded: a range given back after the last dispatch
// that reads it serves later tensors of any size. Contents are whatever was there before.
#include "ze/buffer.hpp"
#include <deque>
#include <map>

namespace zero::qwen_image {
class Scratch {
 public:
  // plan: allocates nothing and hands out empty buffers that must not be dispatched, only to measure used().
  enum class Mode { allocate, plan };
  explicit Scratch(ZeContext& context, Mode mode=Mode::allocate) : context_(context), mode_(mode) {}
  // One block of at least `bytes`, so that ranges of all sizes can merge and split; nothing past 4 GB.
  [[nodiscard]] Status reserve(size_t bytes);
  size_t used() const { return used_; }  // the furthest end of any range, over all blocks laid end to end
  // A 256-byte aligned range from the smallest hole that holds it, else from the unused end of a block. The pointer stays valid as long as this object; the range until give().
  [[nodiscard]] Result<ZeBuffer*> take(size_t bytes);
  [[nodiscard]] Status give(const ZeBuffer*);
  size_t reserved() const { return reserved_; }  // bytes allocated from the driver
 private:
  struct Block {
    ZeBuffer memory;
    std::map<size_t,size_t> free;  // offset to size, never adjacent
    size_t start, size;            // where it begins with all blocks laid end to end, and its length
  };
  struct Taken { size_t block, offset, size; };
  ZeContext& context_;
  std::deque<Block> blocks_;
  std::deque<ZeBuffer> views_;  // ZeArg keeps their addresses, which a deque does not move
  std::map<const ZeBuffer*,Taken> taken_;
  size_t reserved_{}, used_{}, end_{};
  Mode mode_;
  [[nodiscard]] Status add_block(size_t bytes);
};
}

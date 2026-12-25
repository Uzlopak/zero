#include "qwen-image/scratch.hpp"
#include <algorithm>

namespace zero::qwen_image {
namespace {
constexpr size_t align=256, page=size_t(2)<<20;  // whole 2 MiB pages map as large ones
}

Status Scratch::add_block(size_t bytes) {
  // A plan has one block without end.
  const size_t whole=mode_==Mode::plan?size_t(1)<<48:(bytes+page-1)/page*page;
  ZeBuffer memory;
  if (mode_==Mode::allocate) {
    ZERO_ASSIGN(made,ZeBuffer::create(context_,whole,ZeMemory::device,align));
    memory=std::move(made);
    reserved_+=whole;
  }
  blocks_.push_back({std::move(memory),{{0,whole}},end_,whole});
  end_+=whole;
  return {};
}

Status Scratch::reserve(size_t bytes) {
  if (!bytes || bytes>size_t(1)<<40) return failure("Qwen-Image: bad scratch size");
  // The driver refuses single allocations past 4 GB. Past that, one block of the largest size takes most of the
  // tensors, and take() adds smaller blocks as they are needed: without it each large tensor got a block of its own.
  constexpr size_t largest=(size_t(1)<<32)-page;
  if (bytes<=largest) return add_block(bytes);
  return blocks_.empty()?add_block(largest):Status{};
}

Result<ZeBuffer*> Scratch::take(size_t bytes) {
  if (!bytes || bytes>size_t(1)<<40) return failure("Qwen-Image: bad scratch size");
  const size_t size=(bytes+align-1)/align*align;
  size_t index=0, offset=0, smallest=0;
  bool found=false;
  // The smallest hole that holds it, and the unused end of a block only when no hole does: a plan's one block has
  // no end, and the real run must choose as the plan did.
  for (size_t i=0;i<blocks_.size();++i)
    for (const auto& [at,room]:blocks_[i].free) {
      const size_t rank=at+room==blocks_[i].size?SIZE_MAX:room;
      if (room>=size && (!found || rank<smallest)) { index=i; offset=at; smallest=rank; found=true; }
    }
  if (!found) {
    ZERO_CHECK(add_block(size));
    index=blocks_.size()-1;
  }
  Block& block=blocks_[index];
  ZeBuffer view;
  if (mode_==Mode::allocate) {
    ZERO_ASSIGN(made,ZeBuffer::view(block.memory,offset,bytes));
    view=std::move(made);
  }
  used_=std::max(used_,block.start+offset+size);
  const size_t room=block.free.at(offset);
  block.free.erase(offset);
  if (room>size) block.free.emplace(offset+size,room-size);
  views_.push_back(std::move(view));
  taken_.emplace(&views_.back(),Taken{index,offset,size});
  return &views_.back();
}

Status Scratch::give(const ZeBuffer* buffer) {
  const auto taken=taken_.find(buffer);
  if (taken==taken_.end()) return failure("Qwen-Image: scratch range is not in use");
  const auto [index,offset,size]=taken->second;
  taken_.erase(taken);
  auto& free=blocks_[index].free;
  auto [range,inserted]=free.emplace(offset,size);
  if (const auto next=std::next(range);next!=free.end() && range->first+range->second==next->first) {
    range->second+=next->second;
    free.erase(next);
  }
  if (range!=free.begin())
    if (const auto before=std::prev(range);before->first+before->second==range->first) {
      before->second+=range->second;
      free.erase(range);
    }
  return {};
}
}

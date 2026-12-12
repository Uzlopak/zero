#include "ze/ze_arena.hpp"

#include <algorithm>

namespace zero {
Result<ZeBuffer> ZeArena::take(size_t bytes) {
  if (!bytes) return failure("arena view size is zero");
  constexpr size_t page=size_t(2)<<20, align=256;
  const size_t aligned=(bytes+align-1)/align*align;
  for (Block& b:blocks_)
    if (b.memory.size()-b.used>=aligned) {
      ZERO_ASSIGN(view,ZeBuffer::view(b.memory,b.used,bytes));
      b.used+=aligned;
      return view;
    }
  const size_t size=std::max(block_,(aligned+page-1)/page*page);
  ZERO_ASSIGN(memory,ZeBuffer::create(context_,size,ZeMemory::device));
  reserved_+=size;
  blocks_.push_back({std::move(memory),aligned});
  return ZeBuffer::view(blocks_.back().memory,0,bytes);
}
}

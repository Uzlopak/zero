#include "ze/arena.hpp"

#include <algorithm>
#include <limits>

namespace zero {
namespace {
[[nodiscard]] Result<size_t> round_up(size_t bytes, size_t multiple) {
  const size_t remainder=bytes%multiple;
  const size_t padding=remainder?multiple-remainder:0;
  if (bytes>std::numeric_limits<size_t>::max()-padding) return failure("arena size rounding overflows");
  return bytes+padding;
}
}

Result<ZeArena> ZeArena::create(ZeContext& context, size_t block, ZeMemory memory) {
  if (memory!=ZeMemory::device && memory!=ZeMemory::device_unfilled)
    return failure("arena memory must be device or device_unfilled");
  ZERO_ASSIGN(rounded,round_up(std::max(block,size_t(1)),page));
  return ZeArena(context,rounded,memory);
}

Result<ZeBuffer> ZeArena::take(size_t bytes) {
  if (!bytes) return failure("arena view size is zero");
  constexpr size_t align=256;
  ZERO_ASSIGN(aligned,round_up(bytes,align));
  for (Block& b:blocks_)
    if (b.memory.size()-b.used>=aligned) {
      ZERO_ASSIGN(view,ZeBuffer::view(b.memory,b.used,bytes));
      b.used+=aligned;
      return view;
    }
  ZERO_ASSIGN(rounded,round_up(aligned,page));
  const size_t size=std::max(block_,rounded);
  if (size>std::numeric_limits<size_t>::max()-reserved_) return failure("arena reserved size overflows");
  ZERO_ASSIGN(memory,ZeBuffer::create(context_,size,memory_,align));
  ZERO_ASSIGN(view,ZeBuffer::view(memory,0,bytes));
  blocks_.push_back({std::move(memory),aligned});
  reserved_+=size;
  return view;
}
}

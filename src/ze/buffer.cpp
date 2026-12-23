#include "ze/buffer.hpp"
#include <bit>
#include <cstring>

namespace zero {
Result<ZeBuffer> ZeBuffer::create(ZeContext& ctx, size_t bytes, ZeMemory memory, size_t alignment) {
  if (!bytes) return failure("buffer size is zero");
  if (!std::has_single_bit(alignment)) return failure("buffer alignment must be a nonzero power of two");
  if (memory!=ZeMemory::shared && memory!=ZeMemory::device && memory!=ZeMemory::host && memory!=ZeMemory::device_unfilled)
    return failure("unknown kind of buffer memory");
  ze_device_mem_alloc_desc_t device{ZE_STRUCTURE_TYPE_DEVICE_MEM_ALLOC_DESC};
  ze_host_mem_alloc_desc_t host{ZE_STRUCTURE_TYPE_HOST_MEM_ALLOC_DESC};
  ZeBuffer buffer;
  if (memory==ZeMemory::host) {
    ZERO_CHECK(ze_check(zeMemAllocHost(ctx.context(),&host,bytes,alignment,&buffer.pointer_),"zeMemAllocHost"));
    buffer.context_=ctx.context();
    buffer.owns_=true;
    buffer.size_=bytes;
    return buffer;
  }
  if (memory==ZeMemory::device || memory==ZeMemory::device_unfilled) {
    ZERO_CHECK(ze_check(zeMemAllocDevice(ctx.context(),&device,bytes,alignment,ctx.device(),&buffer.pointer_),"zeMemAllocDevice"));
    buffer.context_=ctx.context();
    buffer.owns_=true;
    buffer.size_=bytes;
    if (memory==ZeMemory::device) ZERO_CHECK(ctx.fill_zero(buffer.pointer_,bytes));
    return buffer;
  }
  ZERO_CHECK(ze_check(zeMemAllocShared(ctx.context(),&device,&host,bytes,alignment,ctx.device(),&buffer.pointer_),
                      "zeMemAllocShared"));
  buffer.context_=ctx.context();
  buffer.owns_=true;
  buffer.size_=bytes;
  std::memset(buffer.pointer_,0,bytes);
  return buffer;
}

Result<ZeBuffer> ZeBuffer::view(const ZeBuffer& owner, size_t offset, size_t bytes) {
  if (!owner.pointer_ || !bytes || offset>owner.size_ || bytes>owner.size_-offset)
    return failure("view outside its buffer");
  ZeBuffer buffer;
  buffer.pointer_=static_cast<char*>(owner.pointer_)+offset;
  buffer.context_=owner.context_;
  buffer.weights_=owner.weights_;
  buffer.size_=bytes;
  return buffer;
}

ZeBuffer::~ZeBuffer() {
  if (pointer_ && owns_) ze_release(zeMemFree,context_,pointer_);
}
}

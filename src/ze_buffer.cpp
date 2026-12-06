#include "ze_buffer.hpp"
#include <cstring>

namespace zero {
Result<ZeBuffer> ZeBuffer::create(ZeContext& ctx, size_t bytes, ZeMemory memory) {
  if (!bytes) return failure("buffer size is zero");
  ze_device_mem_alloc_desc_t device{ZE_STRUCTURE_TYPE_DEVICE_MEM_ALLOC_DESC};
  ze_host_mem_alloc_desc_t host{ZE_STRUCTURE_TYPE_HOST_MEM_ALLOC_DESC};
  ZeBuffer buffer;
  if (memory==ZeMemory::device) {
    ZERO_CHECK(ze_check(zeMemAllocDevice(ctx.context(),&device,bytes,64,ctx.device(),&buffer.pointer_),"zeMemAllocDevice"));
    buffer.context_=ctx.context();
    buffer.size_=bytes;
    ZERO_CHECK(ctx.fill_zero(buffer.pointer_,bytes));
    return buffer;
  }
  ZERO_CHECK(ze_check(zeMemAllocShared(ctx.context(),&device,&host,bytes,64,ctx.device(),&buffer.pointer_),
                      "zeMemAllocShared"));
  buffer.context_=ctx.context();
  buffer.size_=bytes;
  std::memset(buffer.pointer_,0,bytes);
  return buffer;
}

ZeBuffer::~ZeBuffer() {
  if (pointer_) zeMemFree(context_,pointer_);
}
}

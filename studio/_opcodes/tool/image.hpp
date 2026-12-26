// One dispatch of a probe kernel whose fourth argument is an image. ZeBatch binds buffers and words only, so this runs
// on a synchronous command list of its own.
#pragma once
#include "ze/buffer.hpp"
#include "ze/module.hpp"

namespace zero::opcodes {
// Fills a side x side R32_UINT image from `texels`, binds it behind a, b and c, and runs one group of `lanes` lanes.
[[nodiscard]] inline Status run_with_image(ZeContext& ze, const ZeKernel& kernel, uint32_t lanes, const ZeBuffer& a,
                                           const ZeBuffer& b, const ZeBuffer& c, uint32_t side, const uint32_t* texels) {
  struct Held {
    ze_command_list_handle_t list{};
    ze_image_handle_t image{};
    ~Held() {
      if (image) zeImageDestroy(image);
      if (list) zeCommandListDestroy(list);
    }
  } held;
  ze_command_queue_desc_t queue{ZE_STRUCTURE_TYPE_COMMAND_QUEUE_DESC};
  queue.ordinal=ze.compute_ordinal();
  queue.mode=ZE_COMMAND_QUEUE_MODE_SYNCHRONOUS;
  ZERO_CHECK(ze_check(zeCommandListCreateImmediate(ze.context(),ze.device(),&queue,&held.list),"zeCommandListCreateImmediate"));
  ze_image_desc_t desc{ZE_STRUCTURE_TYPE_IMAGE_DESC};
  desc.flags=ZE_IMAGE_FLAG_KERNEL_WRITE;
  desc.type=ZE_IMAGE_TYPE_2D;
  desc.format={ZE_IMAGE_FORMAT_LAYOUT_32,ZE_IMAGE_FORMAT_TYPE_UINT,ZE_IMAGE_FORMAT_SWIZZLE_R,
               ZE_IMAGE_FORMAT_SWIZZLE_0,ZE_IMAGE_FORMAT_SWIZZLE_0,ZE_IMAGE_FORMAT_SWIZZLE_1};
  desc.width=side; desc.height=side; desc.depth=1;
  ZERO_CHECK(ze_check(zeImageCreate(ze.context(),ze.device(),&desc,&held.image),"zeImageCreate"));
  ZERO_CHECK(ze_check(zeCommandListAppendImageCopyFromMemory(held.list,held.image,texels,nullptr,nullptr,0,nullptr),
                      "zeCommandListAppendImageCopyFromMemory"));
  ZERO_CHECK(ze_check(zeCommandListAppendBarrier(held.list,nullptr,0,nullptr),"zeCommandListAppendBarrier"));
  ZERO_CHECK(ze_check(zeKernelSetGroupSize(kernel.handle(),lanes,1,1),"zeKernelSetGroupSize"));
  uint32_t index=0;
  for (const ZeBuffer* buffer:{&a,&b,&c}) {
    const void* pointer=buffer->mapped();
    ZERO_CHECK(ze_check(zeKernelSetArgumentValue(kernel.handle(),index++,sizeof pointer,&pointer),"zeKernelSetArgumentValue"));
  }
  ZERO_CHECK(ze_check(zeKernelSetArgumentValue(kernel.handle(),index,sizeof held.image,&held.image),
                      "zeKernelSetArgumentValue"));
  const ze_group_count_t groups{1,1,1};
  return ze_check(zeCommandListAppendLaunchKernel(held.list,kernel.handle(),&groups,nullptr,0,nullptr),
                  "zeCommandListAppendLaunchKernel");
}
}

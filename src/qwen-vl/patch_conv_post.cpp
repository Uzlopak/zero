#include "qwen-vl/patch_conv_post.hpp"
#include <functional>
namespace zero::vl {
namespace {
bool overlap(const ZeBuffer& a,const ZeBuffer& b) {
  const auto* ap=a.data<uint8_t>(); const auto* bp=b.data<uint8_t>();
  const std::less<const uint8_t*> before;
  return before(ap,bp+b.size()) && before(bp,ap+a.size());
}
}
Status record_patch_convolution_post(ZeContext& ctx,ZeBatch& batch,const ZeKernel& kernel,VisionGrid grid,
    const ZeBuffer& packed,const ZeBuffer& weight0,const ZeBuffer& weight1,const ZeBuffer& bias,
    const ZeBuffer& position,const ZeBuffer& output) {
  const uint64_t cells=uint64_t(grid.width)*grid.height;
  if (!cells || cells>1024) return failure("invalid patch convolution grid",ErrorCode::validation);
  const uint64_t rows=cells*4, out_bytes=rows*1152*4;
  for (const ZeBuffer* b : {&packed,&weight0,&weight1,&bias,&position,&output}) {
    if (b->allocation_context()!=ctx.context()) return failure("patch buffer belongs to another context");
  }
  for (const ZeBuffer* b : {&packed,&weight0,&weight1,&bias})
    if (overlap(*b,output)) return failure("patch output overlaps input",ErrorCode::validation);
  // Each lane reads only its own position element, once, before writing that
  // same element. Shifted aliases would race with another lane's load.
  if (position.mapped()!=output.mapped() && overlap(position,output))
    return failure("patch output partially overlaps positions",ErrorCode::validation);
  if (packed.size()<rows*768*2 || weight0.size()<uint64_t(1152)*768*2 || weight1.size()<uint64_t(1152)*768*2 ||
      bias.size()<1152*4 || position.size()<out_bytes || output.size()<out_bytes ||
      uintptr_t(packed.mapped())%4 || uintptr_t(weight0.mapped())%4 || uintptr_t(weight1.mapped())%4 ||
      uintptr_t(bias.mapped())%4 || uintptr_t(position.mapped())%4 || uintptr_t(output.mapped())%4)
    return failure("invalid patch convolution buffers",ErrorCode::validation);
  if (kernel.info().name!="vl_patch_conv_post")
    return failure("unexpected patch convolution kernel");
  return batch.add("vl_patch_conv_post",kernel,{9,uint32_t((rows+31)/32),1},{128,1,1},
                   {packed,weight0,weight1,bias,position,output,ZeArg::u32(uint32_t(rows))});
}
}

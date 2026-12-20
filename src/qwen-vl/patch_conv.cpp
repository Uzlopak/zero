#include "qwen-vl/patch_conv.hpp"
#include <functional>

namespace zero::vl {
namespace {
bool overlap(const ZeBuffer& a,const ZeBuffer& b) {
  const auto* ap=a.data<uint8_t>();
  const auto* bp=b.data<uint8_t>();
  const std::less<const uint8_t*> before;
  return before(ap,bp+b.size()) && before(bp,ap+a.size());
}
}

Status record_patch_convolution(ZeContext& ctx, ZeBatch& batch, const ZeKernel& kernel, VisionGrid grid,
                                const ZeBuffer& packed, const ZeBuffer& weight0, const ZeBuffer& weight1,
                                const ZeBuffer& output) {
  const uint64_t cells=uint64_t(grid.width)*grid.height;
  if (!cells || cells>1024) return failure("invalid patch convolution grid",ErrorCode::validation);
  const uint64_t rows=cells*4, input_bytes=rows*768*2, output_bytes=rows*1152*4, weight_bytes=uint64_t(1152)*768*2;
  for (const ZeBuffer* b : {&packed,&weight0,&weight1,&output})
    if (b->allocation_context()!=ctx.context()) return failure("patch convolution buffer belongs to another context");
  if (packed.size()<input_bytes || weight0.size()<weight_bytes || weight1.size()<weight_bytes || output.size()<output_bytes ||
      uintptr_t(packed.mapped())%4 || uintptr_t(weight0.mapped())%4 || uintptr_t(weight1.mapped())%4 || uintptr_t(output.mapped())%4 ||
      overlap(packed,output) || overlap(weight0,output) || overlap(weight1,output))
    return failure("invalid patch convolution buffers",ErrorCode::validation);
  if (kernel.info().name!="vl_patch_conv_xmx32_128") return failure("unexpected patch convolution kernel");
  const uint32_t groups_y=uint32_t((rows+31)/32);
  return batch.add("vl_patch_conv",kernel,{9,groups_y,1},{128,1,1},
                   {packed,weight0,weight1,output,ZeArg::u32(uint32_t(rows))});
}
}

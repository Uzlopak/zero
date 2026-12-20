#include "qwen-vl/patch_bias.hpp"
#include <functional>
namespace zero::vl {
namespace {
bool overlap(const ZeBuffer& a,const ZeBuffer& b) {
  const auto* ap=a.data<uint8_t>(); const auto* bp=b.data<uint8_t>();
  const std::less<const uint8_t*> before;
  return before(ap,bp+b.size()) && before(bp,ap+a.size());
}
}
Status record_patch_bias(ZeContext& ctx,ZeBatch& batch,const ZeKernel& kernel,VisionGrid grid,
                         const ZeBuffer& input,const ZeBuffer& bias,const ZeBuffer& output) {
  const uint64_t cells=uint64_t(grid.width)*grid.height;
  if (!cells || cells>1024) return failure("invalid patch bias grid",ErrorCode::validation);
  const uint64_t count=cells*4*1152, bytes=count*4;
  for (const ZeBuffer* b : {&input,&bias,&output})
    if (b->allocation_context()!=ctx.context()) return failure("patch bias buffer belongs to another context");
  if (input.size()<bytes || output.size()<bytes || bias.size()<1152*4 ||
      uintptr_t(input.mapped())%4 || uintptr_t(bias.mapped())%4 || uintptr_t(output.mapped())%4 ||
      overlap(bias,output) || (input.mapped()!=output.mapped() && overlap(input,output)))
    return failure("invalid patch bias buffers",ErrorCode::validation);
  if (kernel.info().name!="vl_patch_bias") return failure("unexpected patch bias kernel");
  return batch.add("vl_patch_bias",kernel,{uint32_t((count+127)/128),1,1},{128,1,1},
                   {input,bias,output,ZeArg::u32(uint32_t(count))});
}
}

#include "qwen-vl/patch_position.hpp"
#include <functional>
namespace zero::vl {
Status record_patch_position(ZeContext& ctx,ZeBatch& batch,const ZeKernel& kernel,VisionGrid grid,
                             const ZeBuffer& weights,const ZeBuffer& output) {
  const uint64_t cells=uint64_t(grid.width)*grid.height;
  if (!cells || cells>1024) return failure("invalid patch position grid",ErrorCode::validation);
  const uint64_t count=cells*4*1152;
  if (weights.allocation_context()!=ctx.context() || output.allocation_context()!=ctx.context())
    return failure("patch position buffer belongs to another context");
  const auto* wp=weights.data<uint8_t>(); const auto* op=output.data<uint8_t>();
  const std::less<const uint8_t*> before;
  if (weights.size()<uint64_t(48)*48*1152*4 || output.size()<count*4 ||
      uintptr_t(wp)%4 || uintptr_t(op)%4 || (before(wp,op+output.size()) && before(op,wp+weights.size())))
    return failure("invalid patch position buffers",ErrorCode::validation);
  if (kernel.info().name!="vl_patch_position_ir") return failure("unexpected patch position kernel");
  const float sx=float(grid.width*2-1)/47.0f, sy=float(grid.height*2-1)/47.0f;
  return batch.add("vl_patch_position_ir",kernel,{uint32_t((count+127)/128),1,1},{128,1,1},
                   {weights,output,ZeArg::u32(grid.width),ZeArg::u32(grid.height),ZeArg::f32(sx),ZeArg::f32(sy)});
}
}

#include "qwen-vl/patch_input.hpp"
#include <functional>

namespace zero::vl {
Status record_patch_input(ZeContext& ctx, ZeBatch& batch, const ZeKernel& kernel, VisionGrid grid,
                          const ZeBuffer& rgb, const ZeBuffer& packed) {
  const uint64_t cells = uint64_t(grid.width)*grid.height;
  if (!cells || cells > 1024) return failure("invalid patch grid", ErrorCode::validation);
  const size_t bytes = size_t(cells)*32*32*3;
  if (rgb.allocation_context() != ctx.context() || packed.allocation_context() != ctx.context() ||
      rgb.size() < bytes || packed.size() < bytes*2 || uintptr_t(packed.mapped())%2)
    return failure("invalid patch input buffers", ErrorCode::validation);
  const auto* src = rgb.data<uint8_t>();
  const auto* dst = packed.data<uint8_t>();
  const std::less<const uint8_t*> before;
  if (before(src,dst+bytes*2) && before(dst,src+bytes))
    return failure("patch output overlaps RGB", ErrorCode::validation);
  return batch.add("vl_patch_input",kernel,{2,grid.width*4,grid.height},{128,1,1},
                   {rgb,packed,ZeArg::u32(grid.width)});
}
}

#include "qwen-vl/attention.hpp"
#include <functional>
namespace zero::vl {
Status record_attention(ZeContext& ctx,ZeBatch& batch,const ZeKernel& kernel,VisionGrid grid,
                        const ZeBuffer& qkv,const ZeBuffer& output) {
  const uint64_t cells=uint64_t(grid.width)*grid.height;
  if (!cells || cells>1024) return failure("invalid attention grid",ErrorCode::validation);
  const uint64_t rows=cells*4, bytes=rows*1152*4;
  const auto* ap=qkv.data<uint8_t>(); const auto* bp=output.data<uint8_t>();
  const std::less<const uint8_t*> before;
  if (qkv.allocation_context()!=ctx.context() || output.allocation_context()!=ctx.context() ||
      uintptr_t(qkv.mapped())%4 || uintptr_t(output.mapped())%4 ||
      qkv.size()<bytes*3 || output.size()<bytes ||
      (before(ap,bp+output.size()) && before(bp,ap+qkv.size()))) return failure("invalid attention buffers");
  if (rows<32) {
    if (kernel.info().name!="vl_attention_small_slm") return failure("small grid needs the small attention kernel");
    return batch.add("vl_attention_small_slm",kernel,{1,16,1},{128,1,1},{qkv,output,ZeArg::u32(uint32_t(rows))});
  }
  if (kernel.info().name!="vl_attention") return failure("unexpected attention kernel");
  // The reference divides by the FP16-rounded sqrt(72) using GPU native reciprocal.
  // Keeping the divisor as an argument prevents compile-time reciprocal folding.
  return batch.add("vl_attention",kernel,{uint32_t(rows),16,1},{128,1,1},
                   {qkv,output,ZeArg::u32(uint32_t(rows)),ZeArg::f32(8.484375f)});
}
}

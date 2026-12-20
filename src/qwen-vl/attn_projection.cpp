#include "qwen-vl/attn_projection.hpp"
#include <functional>
namespace zero::vl {
namespace {
bool overlap(const ZeBuffer& a,const ZeBuffer& b) {
  const auto* ap=a.data<uint8_t>(); const auto* bp=b.data<uint8_t>(); const std::less<const uint8_t*> before;
  return before(ap,bp+b.size()) && before(bp,ap+a.size());
}
}
Status record_attn_projection(ZeContext& ctx,ZeBatch& batch,const ZeKernel& kernel,VisionGrid grid,
    const ZeBuffer& input,const ZeBuffer& weight,const ZeBuffer& bias,const ZeBuffer& residual,
    const ZeBuffer& output,uint32_t mode) {
  const uint64_t cells=uint64_t(grid.width)*grid.height;
  if (!cells || cells>1024 || mode>2) return failure("invalid attention projection parameters",ErrorCode::validation);
  const uint64_t rows=cells*4, bytes=rows*1152*4;
  for (const ZeBuffer* b:{&input,&weight,&bias,&residual,&output})
    if (b->allocation_context()!=ctx.context() || uintptr_t(b->mapped())%4) return failure("invalid projection buffer");
  if (input.size()<bytes || residual.size()<bytes || output.size()<bytes || weight.size()<1152u*1152u*2 || bias.size()<1152u*4 ||
      overlap(input,output) || overlap(weight,output) || overlap(bias,output) || overlap(residual,output))
    return failure("invalid attention projection buffers");
  if (kernel.info().name!="vl_attn_projection") return failure("unexpected attention projection kernel");
  return batch.add("vl_attn_projection",kernel,{9,uint32_t((rows+31)/32),1},{128,1,1},
                   {input,weight,bias,residual,output,ZeArg::u32(uint32_t(rows)),ZeArg::u32(mode)});
}
}

#include "qwen-vl/attn_projection_packed.hpp"
#include <functional>
namespace zero::vl {
namespace {
bool overlap(const ZeBuffer& a,const ZeBuffer& b) {
  const auto* ap=a.data<uint8_t>(); const auto* bp=b.data<uint8_t>(); const std::less<const uint8_t*> before;
  return before(ap,bp+b.size()) && before(bp,ap+a.size());
}
}
Status record_attn_projection_packed(ZeContext& ctx,ZeBatch& batch,const ZeKernel& pack,
    const ZeKernel& project,VisionGrid grid,const ZeBuffer& input,const ZeBuffer& weight,
    const ZeBuffer& bias,const ZeBuffer& residual,const ZeBuffer& workspace,
    const ZeBuffer& output,uint32_t mode,bool input_packed) {
  const uint64_t cells=uint64_t(grid.width)*grid.height;
  if(!cells || cells>1024 || mode>2) return failure("invalid attention projection parameters",ErrorCode::validation);
  const uint64_t rows=cells*4, bytes=rows*1152*4;
  for(const ZeBuffer* b:{&input,&weight,&bias,&residual,&workspace,&output})
    if(b->allocation_context()!=ctx.context() || uintptr_t(b->mapped())%4) return failure("invalid projection buffer");
  if(input.size()<(input_packed?bytes/2:bytes) || residual.size()<bytes || output.size()<bytes || workspace.size()<bytes/2 ||
     weight.size()<1152u*1152u*2 || bias.size()<1152u*4 || overlap(input,output) || overlap(weight,output) ||
     overlap(bias,output) || overlap(residual,output) || overlap(input,workspace) || overlap(weight,workspace) ||
     overlap(bias,workspace) || overlap(residual,workspace) || overlap(output,workspace)) return failure("invalid projection buffers");
  if(pack.info().name!="vl_attn_projection_pack" || project.info().name!="vl_attn_projection_packed")
    return failure("unexpected attention projection kernel");
  if(!input_packed) ZERO_CHECK(batch.add("vl_attn_projection_pack",pack,{uint32_t((rows*576+127)/128),1,1},{128,1,1},
                       {input,workspace,ZeArg::u32(uint32_t(rows*576))}));
  return batch.add("vl_attn_projection_packed",project,{9,uint32_t((rows+31)/32),1},{128,1,1},
                   {input_packed?input:workspace,weight,bias,residual,output,ZeArg::u32(uint32_t(rows)),ZeArg::u32(mode)});
}
}

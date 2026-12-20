#include "qwen-vl/attn_projection_split.hpp"
namespace zero::vl {
Status record_attn_projection_split(ZeContext& ctx,ZeBatch& batch,const ZeKernel& pack,
    const ZeKernel& project,const ZeKernel& epilogue,VisionGrid grid,const ZeBuffer& input,
    const ZeBuffer& weight,const ZeBuffer& bias,const ZeBuffer& residual,const ZeBuffer& workspace,
    const ZeBuffer& output,uint32_t mode) {
  if(mode>2 || epilogue.info().name!="vl_attn_projection_epilogue") return failure("invalid projection epilogue");
  ZERO_CHECK(record_attn_projection_packed(ctx,batch,pack,project,grid,input,weight,bias,residual,workspace,output,0));
  if(!mode) return {};
  const uint32_t count=grid.width*grid.height*4*1152;
  return batch.add("vl_attn_projection_epilogue",epilogue,{(count+127)/128,1,1},{128,1,1},
                   {output,bias,residual,ZeArg::u32(count),ZeArg::u32(mode)});
}
}

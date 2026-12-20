#include "qwen-vl/vision_rope.hpp"
#include <cmath>
namespace zero::vl {
Status record_vision_rope(ZeContext& ctx,ZeBatch& batch,const ZeKernel& kernel,VisionGrid grid,const ZeBuffer& qkv) {
  const uint64_t cells=uint64_t(grid.width)*grid.height;
  if(!cells || cells>1024) return failure("invalid vision rope grid");
  const bool joint=kernel.info().name=="vl_vision_rope_joint";
  const uint64_t rows=cells*4, pairs=rows*(joint?1:2)*16*36;
  if(qkv.allocation_context()!=ctx.context() || qkv.size()<rows*3456*4 || uintptr_t(qkv.mapped())%4) return failure("invalid rope buffer");
  if(!joint && kernel.info().name!="vl_vision_rope") return failure("unexpected rope kernel");
  const float theta_scale=std::pow(10000.0f,-2.0f/36.0f);
  return batch.add(kernel.info().name,kernel,{uint32_t((pairs+127)/128),1,1},{128,1,1},
                   {qkv,ZeArg::u32(grid.width),ZeArg::u32(uint32_t(rows)),ZeArg::f32(theta_scale)});
}
}

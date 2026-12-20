#include "qwen-vl/block.hpp"
#include "qwen-vl/layer_norm_pack.hpp"
#include "qwen-vl/qkv_packed.hpp"
#include "qwen-vl/vision_rope.hpp"
#include <functional>
namespace zero::vl {
namespace {
bool overlap(const ZeBuffer& a,const ZeBuffer& b) {
  const auto* ap=a.data<uint8_t>(); const auto* bp=b.data<uint8_t>(); const std::less<const uint8_t*> before;
  return before(ap,bp+b.size()) && before(bp,ap+a.size());
}
}
Status record_block_input(ZeContext& ctx,ZeBatch& batch,const ZeKernel& norm_pack,const ZeKernel& qkv_kernel,
  const ZeKernel& rope,VisionGrid grid,const ZeBuffer& residual,const ZeBuffer& norm_scale,const ZeBuffer& norm_bias,
  const ZeBuffer& weight,const ZeBuffer& bias,const ZeBuffer& scratch,const ZeBuffer& qkv) {
  const uint64_t cells=uint64_t(grid.width)*grid.height;
  if(!cells || cells>1024) return failure("invalid block grid");
  const uint64_t rows=cells*4;
  for(const ZeBuffer* buffer:{&residual,&norm_scale,&norm_bias,&weight,&bias,&scratch,&qkv})
    if(buffer->allocation_context()!=ctx.context() || uintptr_t(buffer->mapped())%4) return failure("invalid block buffer");
  if(residual.size()<rows*1152*4 || norm_scale.size()<1152*4 || norm_bias.size()<1152*4 ||
     weight.size()<uint64_t(3456)*1152*2 || bias.size()<3456*4 || scratch.size()<rows*1152*2 || qkv.size()<rows*3456*4)
    return failure("short block buffer");
  for(const ZeBuffer* buffer:{&residual,&norm_scale,&norm_bias,&weight,&bias})
    if(overlap(*buffer,scratch) || overlap(*buffer,qkv)) return failure("block output overlaps live input");
  if(overlap(scratch,qkv)) return failure("block outputs overlap");
  if((rope.info().name!="vl_vision_rope_joint" && rope.info().name!="vl_rope_interleave") ||
     qkv_kernel.info().name!="vl_qkv_packed64_slm") return failure("unexpected block kernel");
  ZERO_CHECK(record_layer_norm_pack(ctx,batch,norm_pack,grid,residual,norm_scale,norm_bias,scratch));
  ZERO_CHECK(record_qkv_from_packed(ctx,batch,qkv_kernel,grid,scratch,weight,bias,qkv));
  if(rope.info().name=="vl_rope_interleave") return {};
  return record_vision_rope(ctx,batch,rope,grid,qkv);
}
}

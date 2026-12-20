#include "qwen-vl/layer_norm_pack.hpp"
#include <functional>
namespace zero::vl {
namespace {
bool overlap(const ZeBuffer& a,const ZeBuffer& b) {
  const auto* ap=a.data<uint8_t>(); const auto* bp=b.data<uint8_t>(); const std::less<const uint8_t*> before;
  return before(ap,bp+b.size()) && before(bp,ap+a.size());
}
}
Status record_layer_norm_pack(ZeContext& ctx,ZeBatch& batch,const ZeKernel& kernel,VisionGrid grid,
  const ZeBuffer& input,const ZeBuffer& scale,const ZeBuffer& bias,const ZeBuffer& output) {
  const uint64_t cells=uint64_t(grid.width)*grid.height;
  if(!cells || cells>1024) return failure("invalid layer norm grid");
  const uint64_t rows=cells*4;
  for(const ZeBuffer* b:{&input,&scale,&bias,&output}) if(b->allocation_context()!=ctx.context()) return failure("layer norm context mismatch");
  if(input.size()<rows*1152*4 || output.size()<rows*1152*2 || scale.size()<1152*4 || bias.size()<1152*4 ||
     uintptr_t(input.mapped())%4 || uintptr_t(scale.mapped())%4 || uintptr_t(bias.mapped())%4 || uintptr_t(output.mapped())%2 ||
     overlap(input,output) || overlap(scale,output) || overlap(bias,output)) return failure("invalid layer norm buffers");
  const bool compact=kernel.info().name=="vl_norm_pack256";
  if(!compact && kernel.info().name!="vl_layer_norm_pack") return failure("unexpected layer norm kernel");
  return batch.add(kernel.info().name,kernel,{uint32_t(rows),1,1},{compact?256u:1024u,1,1},{input,scale,bias,output});
}
}

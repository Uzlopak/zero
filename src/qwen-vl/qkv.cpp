#include "qwen-vl/qkv.hpp"
#include <functional>
namespace zero::vl {
namespace {
bool overlap(const ZeBuffer& a,const ZeBuffer& b) {
  const auto* ap=a.data<uint8_t>(); const auto* bp=b.data<uint8_t>(); const std::less<const uint8_t*> before;
  return before(ap,bp+b.size()) && before(bp,ap+a.size());
}
}
Status record_qkv(ZeContext& ctx,ZeBatch& batch,const ZeKernel& kernel,VisionGrid grid,
                  const ZeBuffer& input,const ZeBuffer& weight,const ZeBuffer& bias,const ZeBuffer& output) {
  const uint64_t cells=uint64_t(grid.width)*grid.height;
  if (!cells || cells>1024) return failure("invalid QKV grid",ErrorCode::validation);
  const uint64_t rows=cells*4;
  for(const ZeBuffer* b:{&input,&weight,&bias,&output}) if(b->allocation_context()!=ctx.context()) return failure("QKV context mismatch");
  if(input.size()<rows*1152*4 || weight.size()<uint64_t(3456)*1152*2 || bias.size()<3456*4 || output.size()<rows*3456*4 ||
     uintptr_t(input.mapped())%4 || uintptr_t(weight.mapped())%4 || uintptr_t(bias.mapped())%4 || uintptr_t(output.mapped())%4 ||
     overlap(input,output) || overlap(weight,output) || overlap(bias,output)) return failure("invalid QKV buffers");
  if(kernel.info().name!="vl_qkv") return failure("unexpected QKV kernel");
  return batch.add("vl_qkv",kernel,{27,uint32_t((rows+31)/32),1},{128,1,1},{input,weight,bias,output,ZeArg::u32(uint32_t(rows))});
}
}

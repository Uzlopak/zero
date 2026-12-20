#include "qwen-vl/merger_bias.hpp"
#include <functional>
namespace zero::vl {
Status record_merger_bias(ZeContext& ctx,ZeBatch& batch,const ZeKernel& kernel,VisionGrid grid,uint32_t width,
                                const ZeBuffer& input,const ZeBuffer& bias,const ZeBuffer& output) {
  const uint64_t rows=uint64_t(grid.width)*grid.height;
  if (!rows || rows>1024 || (width!=4608 && width!=2048)) return failure("invalid merger shape",ErrorCode::validation);
  for (const ZeBuffer* b : {&input,&bias,&output}) if(b->allocation_context()!=ctx.context() || uintptr_t(b->mapped())%4) return failure("invalid merger buffer",ErrorCode::validation);
  const uint64_t bytes=rows*width*4;
  const std::less<const uint8_t*> before;
  auto overlap=[&](const ZeBuffer& a,const ZeBuffer& b) {return before(a.data<uint8_t>(),b.data<uint8_t>()+b.size()) && before(b.data<uint8_t>(),a.data<uint8_t>()+a.size());};
  if(input.size()<bytes || output.size()<bytes || bias.size()<width*4 || overlap(bias,output) || (input.mapped()!=output.mapped() && overlap(input,output))) return failure("invalid merger buffers",ErrorCode::validation);
  if(kernel.info().name!="vl_merger_bias") return failure("unexpected merger bias kernel",ErrorCode::validation);
  return batch.add("vl_merger_bias",kernel,{uint32_t((rows*width+255)/256),1,1},{256,1,1},
                   {input,bias,output,ZeArg::u32(uint32_t(rows*width)),ZeArg::u32(width)});
}
}

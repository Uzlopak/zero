#include "qwen-vl/merger_matmul.hpp"
#include <functional>
namespace zero::vl {
Status record_merger_matmul(ZeContext& ctx,ZeBatch& batch,const ZeKernel& kernel,VisionGrid grid,uint32_t width,
                            const ZeBuffer& input,const ZeBuffer& weights,const ZeBuffer& output) {
  const uint64_t rows=uint64_t(grid.width)*grid.height;
  if (!rows || rows>1024 || (width!=4608 && width!=2048)) return failure("invalid merger shape",ErrorCode::validation);
  for (const ZeBuffer* b : {&input,&weights,&output})
    if (b->allocation_context()!=ctx.context() || uintptr_t(b->mapped())%4) return failure("invalid merger buffer",ErrorCode::validation);
  const uint64_t in_bytes=rows*4608*4, weight_bytes=uint64_t(width)*4608*2, out_bytes=rows*width*4;
  const std::less<const uint8_t*> before;
  auto overlap=[&](const ZeBuffer& a,const ZeBuffer& b) {return before(a.data<uint8_t>(),b.data<uint8_t>()+b.size()) && before(b.data<uint8_t>(),a.data<uint8_t>()+a.size());};
  if (input.size()<in_bytes || weights.size()<weight_bytes || output.size()<out_bytes || overlap(input,output) || overlap(weights,output))
    return failure("invalid merger buffers",ErrorCode::validation);
  if (kernel.info().name!="vl_merger_matmul") return failure("unexpected merger matmul kernel",ErrorCode::validation);
  return batch.add("vl_merger_matmul",kernel,{width/128,uint32_t((rows+31)/32),1},{128,1,1},
                   {input,weights,output,ZeArg::u32(uint32_t(rows)),ZeArg::u32(width)});
}
}

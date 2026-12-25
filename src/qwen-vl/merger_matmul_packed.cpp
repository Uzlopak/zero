#include "qwen-vl/merger_matmul_packed.hpp"
#include <functional>
namespace zero::vl {
Status record_merger_matmul_packed(ZeContext& ctx,ZeBatch& batch,const ZeKernel& kernel,VisionGrid grid,uint32_t width,
                                   const ZeBuffer& input,const ZeBuffer& weights,const ZeBuffer& output) {
  const uint64_t rows=uint64_t(grid.width)*grid.height;
  if(!rows || rows>1024 || (width!=4608 && width!=2048 && width!=4096)) return failure("invalid merger shape",ErrorCode::validation);
  for(const ZeBuffer* b : {&input,&weights,&output}) if(b->allocation_context()!=ctx.context() || uintptr_t(b->mapped())%4) return failure("invalid merger buffer",ErrorCode::validation);
  const std::less<const uint8_t*> before;
  auto overlap=[&](const ZeBuffer& a,const ZeBuffer& b) {return before(a.data<uint8_t>(),b.data<uint8_t>()+b.size()) && before(b.data<uint8_t>(),a.data<uint8_t>()+a.size());};
  if(input.size()<rows*4608*2 || weights.size()<uint64_t(width)*4608*2 || output.size()<rows*width*4 || overlap(input,output) || overlap(weights,output)) return failure("invalid merger buffers",ErrorCode::validation);
  const bool slm=kernel.info().name=="vl_merger_matmul_slm";
  const bool slm96=kernel.info().name=="vl_merger_matmul_slm96";
  if(!slm && !slm96 && kernel.info().name!="vl_merger_matmul_packed") return failure("unexpected packed matmul kernel",ErrorCode::validation);
  const uint32_t tile=slm96?96u:slm?64u:32u;
  return batch.add(kernel.info().name,kernel,{width/128,uint32_t((rows+tile-1)/tile),1},{128,1,1},
                   {input,weights,output,ZeArg::u32(uint32_t(rows)),ZeArg::u32(width)});
}
}

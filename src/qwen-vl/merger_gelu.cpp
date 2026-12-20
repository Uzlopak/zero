#include "qwen-vl/merger_gelu.hpp"
#include <functional>
namespace zero::vl {
Status record_merger_gelu(ZeContext& ctx,ZeBatch& batch,const ZeKernel& kernel,VisionGrid grid,
                           const ZeBuffer& input,const ZeBuffer& output) {
  const uint64_t rows=uint64_t(grid.width)*grid.height;
  if(!rows || rows>1024) return failure("invalid merger shape",ErrorCode::validation);
  for(const ZeBuffer* b : {&input,&output}) if(b->allocation_context()!=ctx.context() || uintptr_t(b->mapped())%4) return failure("invalid merger buffer",ErrorCode::validation);
  const uint64_t count=rows*4608, bytes=count*4;
  const auto* a=input.data<uint8_t>(); const auto* b=output.data<uint8_t>(); const std::less<const uint8_t*> before;
  if(input.size()<bytes || output.size()<bytes || (a!=b && before(a,b+output.size()) && before(b,a+input.size()))) return failure("invalid merger buffers",ErrorCode::validation);
  if(kernel.info().name!="vl_merger_gelu_mad") return failure("unexpected merger GELU kernel",ErrorCode::validation);
  return batch.add("vl_merger_gelu",kernel,{uint32_t((count+255)/256),1,1},{256,1,1},{input,output,ZeArg::u32(uint32_t(count))});
}
}

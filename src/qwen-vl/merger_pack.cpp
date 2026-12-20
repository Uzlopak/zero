#include "qwen-vl/merger_pack.hpp"
#include <functional>
namespace zero::vl {
Status record_merger_pack(ZeContext& ctx,ZeBatch& batch,const ZeKernel& kernel,VisionGrid grid,
                           const ZeBuffer& input,const ZeBuffer& bias,const ZeBuffer& output) {
  const uint64_t rows=uint64_t(grid.width)*grid.height;
  if(!rows || rows>1024) return failure("invalid merger shape",ErrorCode::validation);
  for(const ZeBuffer* b : {&input,&bias,&output}) if(b->allocation_context()!=ctx.context() || uintptr_t(b->mapped())%4) return failure("invalid merger buffer",ErrorCode::validation);
  const uint64_t count=rows*4608; const std::less<const uint8_t*> before;
  auto overlap=[&](const ZeBuffer& a,const ZeBuffer& b) {return before(a.data<uint8_t>(),b.data<uint8_t>()+b.size()) && before(b.data<uint8_t>(),a.data<uint8_t>()+a.size());};
  if(input.size()<count*4 || bias.size()<4608*4 || output.size()<count*2 || overlap(input,output) || overlap(bias,output)) return failure("invalid merger buffers",ErrorCode::validation);
  if(kernel.info().name!="vl_merger_pack") return failure("unexpected merger pack kernel",ErrorCode::validation);
  return batch.add("vl_merger_pack",kernel,{uint32_t((count/2+255)/256),1,1},{256,1,1},{input,bias,output,ZeArg::u32(uint32_t(count/2))});
}
}

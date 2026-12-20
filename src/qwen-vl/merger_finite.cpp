#include "qwen-vl/merger_finite.hpp"
#include <functional>
namespace zero::vl {
Status record_merger_finite(ZeContext& ctx,ZeBatch& batch,const ZeKernel& kernel,VisionGrid grid,
                            const ZeBuffer& rows,const ZeBuffer& flag) {
  const uint64_t cells=uint64_t(grid.width)*grid.height;
  if (!cells || cells>1024) return failure("invalid merger grid",ErrorCode::validation);
  for (const ZeBuffer* b : {&rows,&flag})
    if (b->allocation_context()!=ctx.context() || uintptr_t(b->mapped())%4) return failure("invalid merger buffer",ErrorCode::validation);
  const uint64_t bytes=cells*2048*4;
  const auto* a=rows.data<uint8_t>(); const auto* b=flag.data<uint8_t>();
  const std::less<const uint8_t*> before;
  if (rows.size()<bytes || flag.size()<4 || (before(a,b+4) && before(b,a+bytes)))
    return failure("invalid merger buffers",ErrorCode::validation);
  if (kernel.info().name!="vl_merger_finite") return failure("unexpected merger finite kernel",ErrorCode::validation);
  return batch.add("vl_merger_finite",kernel,{1,1,1},{256,1,1},{rows,flag,ZeArg::u32(uint32_t(cells*2048))});
}
}

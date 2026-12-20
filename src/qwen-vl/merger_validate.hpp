#pragma once
#include "qwen-vl/merger.hpp"
#include <array>
#include <functional>
namespace zero::vl::detail {
// Reject overlap before recording any dispatch, including storage read later in the graph.
inline Status validate_merger_storage(ZeContext& ctx,VisionGrid grid,MergerWeights w,
                                      const ZeBuffer& input,const ZeBuffer& a,const ZeBuffer& b,
                                      const ZeBuffer& out,const ZeBuffer& flag,uint32_t output_rows=0) {
  const uint64_t rows=uint64_t(grid.width)*grid.height;
  if(!rows || rows>1024) return failure("invalid merger grid",ErrorCode::validation);
  const std::array<const ZeBuffer*,11> buffers{&input,&a,&b,&out,&flag,&w.norm_scale,&w.norm_bias,&w.up,&w.up_bias,&w.down,&w.down_bias};
  const std::array<uint64_t,11> sizes{rows*4608*4,rows*4608*4,rows*4608*4,(output_rows?output_rows:rows)*2048*4,4,
                                      1152*4,1152*4,uint64_t(4608)*4608*2,4608*4,uint64_t(2048)*4608*2,2048*4};
  for(size_t i=0;i<buffers.size();++i)
    if(buffers[i]->allocation_context()!=ctx.context() || uintptr_t(buffers[i]->mapped())%4 || buffers[i]->size()<sizes[i])
      return failure("invalid merger buffer",ErrorCode::validation);
  const std::less<const uint8_t*> before;
  for(size_t i=0;i<5;++i) for(size_t j=i+1;j<buffers.size();++j) {
    auto* a0=buffers[i]->data<uint8_t>(); auto* b0=buffers[j]->data<uint8_t>();
    if(before(a0,b0+sizes[j]) && before(b0,a0+sizes[i])) return failure("overlapping merger buffers",ErrorCode::validation);
  }
  return {};
}
}

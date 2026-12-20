#include "qwen-vl/projection_batch_overlay.hpp"
#include <functional>
namespace zero::vl {
Status record_projection_overlay(ZeContext& ctx,ZeBatch& batch,const ZeKernel& kernel,const ProjectionBatch& plan,
                                 const ZeBuffer& positions,const ZeBuffer& step,const ZeBuffer& residual,uint32_t streams) {
  if(!streams || streams>16 || plan.ranges.empty() || plan.ranges.size()!=plan.prompt.identity.spans.size() ||
     plan.prompt.tokens.size()>UINT32_MAX || plan.prompt.positions.size()<plan.prompt.tokens.size())
    return failure("invalid projection overlay plan",ErrorCode::validation);
  for(const ZeBuffer* b:{&positions,&step,&residual})
    if(b->allocation_context()!=ctx.context() || uintptr_t(b->mapped())%4) return failure("invalid overlay buffer",ErrorCode::validation);
  const uint64_t residual_bytes=uint64_t(plan.prompt.tokens.size())*streams*2048*4;
  if(positions.size()<plan.overlay_positions.size()*sizeof(VisionPosition) || step.size()<4 || residual.size()<residual_bytes ||
     kernel.info().name!="vision_embed") return failure("invalid overlay buffers",ErrorCode::validation);
  const std::less<const uint8_t*> before;
  auto overlaps=[&](const ZeBuffer& a,const ZeBuffer& b) {return before(a.data<uint8_t>(),b.data<uint8_t>()+b.size()) && before(b.data<uint8_t>(),a.data<uint8_t>()+a.size());};
  if(overlaps(residual,positions) || overlaps(residual,step)) return failure("overlapping overlay buffers",ErrorCode::validation);
  uint64_t first=1;
  for(size_t i=0;i<plan.ranges.size();++i) {
    const auto& range=plan.ranges[i]; const auto& span=plan.prompt.identity.spans[i]; const auto* rows=range.lease.device_rows();
    const uint64_t count=uint64_t(span.width)*span.height; const auto grid=range.lease.grid();
    if(!rows || rows->allocation_context()!=ctx.context() || !count || count!=range.rows || grid.width!=span.width || grid.height!=span.height ||
       range.first_row!=first || first-1+count>plan.overlay_positions.size() || span.start>plan.prompt.tokens.size() ||
       count>plan.prompt.tokens.size()-span.start || rows->size()<count*2048*4 || overlaps(residual,*rows))
      return failure("invalid projection overlay range",ErrorCode::validation);
    for(size_t j=0;j<count;++j) {
      const auto global=plan.prompt.positions[span.start+j]; const auto local=plan.overlay_positions[size_t(first-1)+j];
      if(global.row!=first+j || local.row!=j+1 || global.time!=local.time || global.height!=local.height || global.width!=local.width)
        return failure("invalid projection overlay positions",ErrorCode::validation);
    }
    first+=count;
  }
  if(first-1!=plan.overlay_positions.size()) return failure("extra overlay positions",ErrorCode::validation);
  for(size_t i=0;i<plan.ranges.size();++i) {
    const auto& range=plan.ranges[i]; const auto& span=plan.prompt.identity.spans[i]; ZERO_CHECK(range.lease.retain(ctx,batch));
    const size_t residual_offset=span.start*size_t(streams)*2048*4;
    const size_t position_offset=size_t(range.first_row-1)*sizeof(VisionPosition);
    ZERO_CHECK(batch.add("vision_embed",kernel,{16,range.rows,1},{128,1,1},
                         {ZeArg(residual,residual_offset),*range.lease.device_rows(),ZeArg(positions,position_offset),step,
                          ZeArg::u32(2048),ZeArg::u32(streams)}));
  }
  return {};
}
}

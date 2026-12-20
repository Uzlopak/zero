#include "qwen-vl/merger_fused.hpp"
#include "qwen-vl/merger_validate.hpp"
#include "qwen-vl/layer_norm.hpp"
#include "qwen-vl/merger_matmul_packed.hpp"
#include "qwen-vl/merger_pack.hpp"
#include "model/projector.hpp"
namespace zero::vl {
Status record_merger_fused(ZeContext& ctx,ZeBatch& batch,VisionGrid grid,MergerFusedKernels k,MergerWeights w,
                            const ZeBuffer& input,const ZeBuffer& a,const ZeBuffer& b,const ZeBuffer& out,const ZeBuffer& flag) {
  const MergerDestination dst{grid,&out};
  return record_merger_group(ctx,batch,{&dst,1},k,w,input,a,b,flag);
}
Status record_merger_group(ZeContext& ctx,ZeBatch& batch,std::span<const MergerDestination> outputs,
                           MergerFusedKernels k,MergerWeights w,const ZeBuffer& input,const ZeBuffer& a,
                           const ZeBuffer& b,const ZeBuffer& flag) {
  if(outputs.empty() || outputs.size()>max_images) return failure("invalid merger group");
  uint32_t rows=0;
  for(size_t i=0;i<outputs.size();++i) {
    const auto& dst=outputs[i];
    const auto n=uint64_t(dst.grid.width)*dst.grid.height;
    if(!dst.output || !n || n>1024-rows) return failure("invalid merger segment",ErrorCode::validation);
    const auto start=uintptr_t(dst.output->mapped());
    for(const auto& prev:outputs.first(i)) {
      const auto other=uintptr_t(prev.output->mapped());
      const auto bytes=prev.grid.width*prev.grid.height*2048*4;
      if(other<=start ? start-other<bytes : other-start<n*2048*4)
        return failure("overlapping image outputs",ErrorCode::validation);
    }
    rows+=uint32_t(n);
  }
  const VisionGrid grid{rows,1};
  for(const auto& dst:outputs)
    ZERO_CHECK(detail::validate_merger_storage(ctx,grid,w,input,a,b,*dst.output,flag,dst.grid.width*dst.grid.height));
  if(k.input_pack_init.info().name!="vl_merger_input_pack_init" || k.bias_finite.info().name!="vl_merger_bias_finite")
    return failure("unexpected merger fused kernel",ErrorCode::validation);
  ZERO_CHECK(record_layer_norm(ctx,batch,k.norm,grid,input,w.norm_scale,w.norm_bias,a));
  const uint32_t words=rows*2304;
  // The batch barriers make the flag initialization visible before final-bias atomics on every replay.
  ZERO_CHECK(batch.add("vl_merger_input_pack_init",k.input_pack_init,{(words+255)/256,1,1},{256,1,1},{a,b,ZeArg::u32(words),flag}));
  ZERO_CHECK(record_merger_matmul_packed(ctx,batch,k.matmul_packed,grid,4608,b,w.up,a));
  ZERO_CHECK(record_merger_pack(ctx,batch,k.pack,grid,a,w.up_bias,b));
  // Write into independent leases directly. Only the initializer sets the flag
  // to one, so a failed segment cannot be hidden by a later successful one.
  size_t offset=0;
  for(const auto& dst:outputs) {
    const uint32_t n=dst.grid.width*dst.grid.height,count=n*2048;
    ZERO_ASSIGN(segment,ZeBuffer::view(b,offset,n*4608*2));
    ZERO_CHECK(record_merger_matmul_packed(ctx,batch,k.matmul_packed,dst.grid,2048,segment,w.down,*dst.output));
    ZERO_CHECK(batch.add("vl_merger_bias_finite",k.bias_finite,{(count+255)/256,1,1},{256,1,1},{*dst.output,w.down_bias,ZeArg::u32(count),flag}));
    offset+=segment.size();
  }
  return {};
}
}

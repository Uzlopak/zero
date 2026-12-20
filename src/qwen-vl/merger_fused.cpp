#include "qwen-vl/merger_fused.hpp"
#include "qwen-vl/merger_validate.hpp"
#include "qwen-vl/layer_norm.hpp"
#include "qwen-vl/merger_matmul_packed.hpp"
#include "qwen-vl/merger_pack.hpp"
namespace zero::vl {
Status record_merger_fused(ZeContext& ctx,ZeBatch& batch,VisionGrid grid,MergerFusedKernels k,MergerWeights w,
                            const ZeBuffer& input,const ZeBuffer& a,const ZeBuffer& b,const ZeBuffer& out,const ZeBuffer& flag) {
  ZERO_CHECK(detail::validate_merger_storage(ctx,grid,w,input,a,b,out,flag));
  if(k.input_pack_init.info().name!="vl_merger_input_pack_init" || k.bias_finite.info().name!="vl_merger_bias_finite")
    return failure("unexpected merger fused kernel",ErrorCode::validation);
  ZERO_CHECK(record_layer_norm(ctx,batch,k.norm,grid,input,w.norm_scale,w.norm_bias,a));
  const uint32_t rows=grid.width*grid.height, words=rows*2304;
  // The batch barriers make the flag initialization visible before final-bias atomics on every replay.
  ZERO_CHECK(batch.add("vl_merger_input_pack_init",k.input_pack_init,{(words+255)/256,1,1},{256,1,1},{a,b,ZeArg::u32(words),flag}));
  ZERO_CHECK(record_merger_matmul_packed(ctx,batch,k.matmul_packed,grid,4608,b,w.up,a));
  ZERO_CHECK(record_merger_pack(ctx,batch,k.pack,grid,a,w.up_bias,b));
  ZERO_CHECK(record_merger_matmul_packed(ctx,batch,k.matmul_packed,grid,2048,b,w.down,out));
  const uint32_t count=rows*2048;
  return batch.add("vl_merger_bias_finite",k.bias_finite,{(count+255)/256,1,1},{256,1,1},{out,w.down_bias,ZeArg::u32(count),flag});
}
}

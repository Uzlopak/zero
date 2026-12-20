#include "qwen-vl/merger_prepacked.hpp"
#include "qwen-vl/merger_validate.hpp"
#include "qwen-vl/layer_norm.hpp"
#include "qwen-vl/merger_bias.hpp"
#include "qwen-vl/merger_finite.hpp"
#include "qwen-vl/merger_matmul_packed.hpp"
#include "qwen-vl/merger_pack.hpp"
namespace zero::vl {
Status record_merger_prepacked(ZeContext& ctx,ZeBatch& batch,VisionGrid grid,MergerPrepackedKernels k,MergerWeights w,
                               const ZeBuffer& input,const ZeBuffer& a,const ZeBuffer& b,const ZeBuffer& out,const ZeBuffer& flag) {
  ZERO_CHECK(detail::validate_merger_storage(ctx,grid,w,input,a,b,out,flag));
  if(k.input_pack.info().name!="vl_merger_input_pack") return failure("unexpected merger input pack kernel",ErrorCode::validation);
  ZERO_CHECK(record_layer_norm(ctx,batch,k.base.norm,grid,input,w.norm_scale,w.norm_bias,a));
  const uint32_t words=grid.width*grid.height*2304;
  ZERO_CHECK(batch.add("vl_merger_input_pack",k.input_pack,{(words+255)/256,1,1},{256,1,1},{a,b,ZeArg::u32(words)}));
  ZERO_CHECK(record_merger_matmul_packed(ctx,batch,k.matmul_packed,grid,4608,b,w.up,a));
  ZERO_CHECK(record_merger_pack(ctx,batch,k.pack,grid,a,w.up_bias,b));
  ZERO_CHECK(record_merger_matmul_packed(ctx,batch,k.matmul_packed,grid,2048,b,w.down,out));
  ZERO_CHECK(record_merger_bias(ctx,batch,k.base.bias,grid,2048,out,w.down_bias,out));
  return record_merger_finite(ctx,batch,k.base.finite,grid,out,flag);
}
}

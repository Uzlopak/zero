#include "qwen-vl/merger_packed.hpp"
#include "qwen-vl/layer_norm.hpp"
#include "qwen-vl/merger_bias.hpp"
#include "qwen-vl/merger_finite.hpp"
#include "qwen-vl/merger_validate.hpp"
#include "qwen-vl/merger_matmul.hpp"
#include "qwen-vl/merger_matmul_packed.hpp"
#include "qwen-vl/merger_pack.hpp"
namespace zero::vl {
Status record_merger_packed(ZeContext& ctx,ZeBatch& batch,VisionGrid grid,MergerPackedKernels k,MergerWeights w,
                            const ZeBuffer& input,const ZeBuffer& a,const ZeBuffer& b,const ZeBuffer& out,const ZeBuffer& flag) {
  ZERO_CHECK(detail::validate_merger_storage(ctx,grid,w,input,a,b,out,flag));
  ZERO_CHECK(record_layer_norm(ctx,batch,k.base.norm,grid,input,w.norm_scale,w.norm_bias,a));
  ZERO_CHECK(record_merger_matmul(ctx,batch,k.base.matmul,grid,4608,a,w.up,b));
  ZERO_CHECK(record_merger_pack(ctx,batch,k.pack,grid,b,w.up_bias,a));
  ZERO_CHECK(record_merger_matmul_packed(ctx,batch,k.matmul_packed,grid,2048,a,w.down,out));
  ZERO_CHECK(record_merger_bias(ctx,batch,k.base.bias,grid,2048,out,w.down_bias,out));
  return record_merger_finite(ctx,batch,k.base.finite,grid,out,flag);
}
}

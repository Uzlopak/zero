#include "qwen-vl/merger.hpp"
#include "qwen-vl/layer_norm.hpp"
#include "qwen-vl/merger_bias.hpp"
#include "qwen-vl/merger_finite.hpp"
#include "qwen-vl/merger_validate.hpp"
#include "qwen-vl/merger_gelu.hpp"
#include "qwen-vl/merger_matmul.hpp"
namespace zero::vl {
Status record_merger(ZeContext& ctx,ZeBatch& batch,VisionGrid grid,MergerKernels k,MergerWeights w,
                     const ZeBuffer& input,const ZeBuffer& a,const ZeBuffer& b,const ZeBuffer& out,const ZeBuffer& flag) {
  ZERO_CHECK(detail::validate_merger_storage(ctx,grid,w,input,a,b,out,flag));
  ZERO_CHECK(record_layer_norm(ctx,batch,k.norm,grid,input,w.norm_scale,w.norm_bias,a));
  // Four adjacent normalized patch rows already form each 4608-channel merger row.
  ZERO_CHECK(record_merger_matmul(ctx,batch,k.matmul,grid,4608,a,w.up,b));
  ZERO_CHECK(record_merger_bias(ctx,batch,k.bias,grid,4608,b,w.up_bias,b));
  ZERO_CHECK(record_merger_gelu(ctx,batch,k.gelu,grid,b,b));
  ZERO_CHECK(record_merger_matmul(ctx,batch,k.matmul,grid,2048,b,w.down,out));
  ZERO_CHECK(record_merger_bias(ctx,batch,k.bias,grid,2048,out,w.down_bias,out));
  return record_merger_finite(ctx,batch,k.finite,grid,out,flag);
}
}

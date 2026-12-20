#pragma once
#include "model/vision.hpp"
#include "ze/batch.hpp"
namespace zero::vl {
// Record the first block up to attention: residual FP32 [P,1152] is preserved;
// scratch F16 [P,1152], QKV FP32 [P,3,16,72] has rotated Q/K and unchanged V.
// With vl_rope_interleave the attention packer performs rotation instead.
[[nodiscard]] Status record_block_input(ZeContext& ctx,ZeBatch& batch,const ZeKernel& norm_pack,
  const ZeKernel& qkv_kernel,const ZeKernel& rope,VisionGrid grid,const ZeBuffer& residual,
  const ZeBuffer& norm_scale,const ZeBuffer& norm_bias,const ZeBuffer& weight,const ZeBuffer& bias,
  const ZeBuffer& scratch,const ZeBuffer& qkv);
}

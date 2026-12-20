#pragma once
#include "model/vision.hpp"
#include "ze/batch.hpp"
namespace zero::vl {
// FP32 [P,1152] -> temporary F16 [P,1152] -> FP32 [P,3,16,72].
[[nodiscard]] Status record_qkv_packed(ZeContext& ctx,ZeBatch& batch,const ZeKernel& pack,const ZeKernel& kernel,
  VisionGrid grid,const ZeBuffer& input,const ZeBuffer& weight,const ZeBuffer& bias,const ZeBuffer& workspace,const ZeBuffer& output);
[[nodiscard]] Status record_qkv_from_packed(ZeContext& ctx,ZeBatch& batch,const ZeKernel& kernel,VisionGrid grid,
  const ZeBuffer& workspace,const ZeBuffer& weight,const ZeBuffer& bias,const ZeBuffer& output);
}

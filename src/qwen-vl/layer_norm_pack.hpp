#pragma once
#include "model/vision.hpp"
#include "ze/batch.hpp"
namespace zero::vl {
// FP32 [P,1152] -> reference-rounded affine FP32 -> F16 [P,1152].
[[nodiscard]] Status record_layer_norm_pack(ZeContext& ctx,ZeBatch& batch,const ZeKernel& kernel,VisionGrid grid,
  const ZeBuffer& input,const ZeBuffer& scale,const ZeBuffer& bias,const ZeBuffer& output);
}

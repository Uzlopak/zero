#pragma once
#include "model/vision.hpp"
#include "ze/batch.hpp"
namespace zero::vl {
// FP16 packed input and temporal weights, FP32 bias and merge-ordered positions;
// output is FP32 [4*grid.width*grid.height,1152] and may replace position in place.
[[nodiscard]] Status record_patch_convolution_post(ZeContext& ctx, ZeBatch& batch, const ZeKernel& kernel,
  VisionGrid grid, const ZeBuffer& packed, const ZeBuffer& weight0, const ZeBuffer& weight1,
  const ZeBuffer& bias, const ZeBuffer& position, const ZeBuffer& output);
}

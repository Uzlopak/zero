#pragma once
#include "model/vision.hpp"
#include "ze/batch.hpp"
namespace zero::vl {
// FP32 [4*grid.width*grid.height,1152], affine vectors FP32 [1152].
[[nodiscard]] Status record_layer_norm(ZeContext& ctx, ZeBatch& batch, const ZeKernel& kernel,
  VisionGrid grid, const ZeBuffer& input, const ZeBuffer& scale, const ZeBuffer& bias, const ZeBuffer& output);
}

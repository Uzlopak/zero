#pragma once
#include "model/vision.hpp"
#include "ze/batch.hpp"
namespace zero::vl {
// FP32 [48,48,1152] learned grid -> FP32 [4*grid.width*grid.height,1152] merge order.
[[nodiscard]] Status record_patch_position(ZeContext& ctx, ZeBatch& batch, const ZeKernel& kernel,
                                           VisionGrid grid, const ZeBuffer& weights, const ZeBuffer& output);
}

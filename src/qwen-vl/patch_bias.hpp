#pragma once
#include "model/vision.hpp"
#include "ze/batch.hpp"
namespace zero::vl {
// FP32 [4*grid.width*grid.height,1152] plus FP32 [1152]. Exact in-place output is supported.
[[nodiscard]] Status record_patch_bias(ZeContext& ctx, ZeBatch& batch, const ZeKernel& kernel,
                                       VisionGrid grid, const ZeBuffer& input,
                                       const ZeBuffer& bias, const ZeBuffer& output);
}

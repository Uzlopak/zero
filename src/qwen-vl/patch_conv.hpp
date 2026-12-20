#pragma once
#include "model/vision.hpp"
#include "ze/batch.hpp"

namespace zero::vl {
// Packed F16 [4*grid.width*grid.height,768], temporal weights F16
// [1152,768], output FP32 [4*grid.width*grid.height,1152].
[[nodiscard]] Status record_patch_convolution(ZeContext& ctx, ZeBatch& batch, const ZeKernel& kernel,
                                              VisionGrid grid, const ZeBuffer& packed,
                                              const ZeBuffer& weight0, const ZeBuffer& weight1,
                                              const ZeBuffer& output);
}

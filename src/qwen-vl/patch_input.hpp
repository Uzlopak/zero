#pragma once
#include "model/vision.hpp"
#include "ze/batch.hpp"

namespace zero::vl {
// RGB8 [H*32,W*32,3] -> GGML's F16 convolution input [H,W,2,2,3,16,16].
// The same packed rows supply both temporal weights for a still image.
[[nodiscard]] Status record_patch_input(ZeContext& ctx, ZeBatch& batch, const ZeKernel& kernel,
                                        VisionGrid grid, const ZeBuffer& rgb, const ZeBuffer& packed);
}

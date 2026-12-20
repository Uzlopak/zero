#pragma once
#include "model/vision.hpp"
#include "ze/batch.hpp"
namespace zero::vl {
// Applies tanh GELU to FP32 [grid.width*grid.height,4608]. In-place is allowed.
[[nodiscard]] Status record_merger_gelu(ZeContext&,ZeBatch&,const ZeKernel&,VisionGrid,
                                        const ZeBuffer& input,const ZeBuffer& output);
}

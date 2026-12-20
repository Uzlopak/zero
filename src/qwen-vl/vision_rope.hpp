#pragma once
#include "model/vision.hpp"
#include "ze/batch.hpp"
namespace zero::vl {
// In-place FP32 [P,3,16,72], strides [3456,1152,72,1]; V is untouched.
[[nodiscard]] Status record_vision_rope(ZeContext& ctx,ZeBatch& batch,const ZeKernel& kernel,VisionGrid grid,const ZeBuffer& qkv);
}

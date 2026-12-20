#pragma once
#include "model/vision.hpp"
#include "ze/batch.hpp"
namespace zero::vl {
// FP32 [P,1152], F16 [3456,1152], FP32 bias [3456] -> FP32 [P,3,16,72].
// P=4*grid.width*grid.height; contiguous element strides are [3456,1152,72,1].
[[nodiscard]] Status record_qkv(ZeContext& ctx,ZeBatch& batch,const ZeKernel& kernel,VisionGrid grid,
                                 const ZeBuffer& input,const ZeBuffer& weight,const ZeBuffer& bias,const ZeBuffer& output);
}

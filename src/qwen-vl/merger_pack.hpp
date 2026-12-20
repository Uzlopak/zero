#pragma once
#include "model/vision.hpp"
#include "ze/batch.hpp"
namespace zero::vl {
// FP32 [R,4608] plus bias and tanh GELU, converted once to F16 [R,4608].
[[nodiscard]] Status record_merger_pack(ZeContext&,ZeBatch&,const ZeKernel&,VisionGrid,
                                        const ZeBuffer& input,const ZeBuffer& bias,const ZeBuffer& output);
}

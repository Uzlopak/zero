#pragma once
#include "model/vision.hpp"
#include "ze/batch.hpp"
namespace zero::vl {
// FP32 [R,width] + FP32 [width].
[[nodiscard]] Status record_merger_bias(ZeContext&,ZeBatch&,const ZeKernel&,VisionGrid,uint32_t width,
                                              const ZeBuffer& input,const ZeBuffer& bias,const ZeBuffer& output);
}

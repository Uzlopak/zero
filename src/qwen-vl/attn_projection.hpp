#pragma once
#include "model/vision.hpp"
#include "ze/batch.hpp"
namespace zero::vl {
// Inputs and output are FP32 [4*grid.width*grid.height,1152]; weights are
// FP16 [1152,1152], bias FP32 [1152]. Mode 0 writes the projection, mode 1
// adds bias, and mode 2 adds bias then residual with separate FP32 rounding.
[[nodiscard]] Status record_attn_projection(ZeContext&,ZeBatch&,const ZeKernel&,VisionGrid,
    const ZeBuffer& input,const ZeBuffer& weight,const ZeBuffer& bias,const ZeBuffer& residual,
    const ZeBuffer& output,uint32_t mode);
}

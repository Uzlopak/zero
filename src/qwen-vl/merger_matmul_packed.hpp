#pragma once
#include "model/vision.hpp"
#include "ze/batch.hpp"
namespace zero::vl {
// F16 [R,4608] times F16 [width,4608] to FP32 [R,width].
[[nodiscard]] Status record_merger_matmul_packed(ZeContext&,ZeBatch&,const ZeKernel&,VisionGrid,uint32_t width,
                                                 const ZeBuffer& input,const ZeBuffer& weights,const ZeBuffer& output);
}

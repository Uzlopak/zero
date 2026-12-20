#pragma once
#include "model/vision.hpp"
#include "ze/batch.hpp"
namespace zero::vl {
// FP32 [R,4608] times row-major F16 [width,4608] to FP32 [R,width].
// width is 4608 for mm.0 and 2048 for mm.2. Buffers remain live through replay.
[[nodiscard]] Status record_merger_matmul(ZeContext&,ZeBatch&,const ZeKernel&,VisionGrid,uint32_t width,
                                          const ZeBuffer& input,const ZeBuffer& weights,const ZeBuffer& output);
}

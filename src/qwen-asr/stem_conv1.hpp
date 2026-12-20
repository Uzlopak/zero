#pragma once
#include "ze/batch.hpp"

namespace zero::asr {
// BF16 input [chunks,1,128,width], weight [480,1,3,3], bias [480],
// output [chunks,480,64,ceil(width/2)]. Recorded buffers must outlive replay.
[[nodiscard]] Status record_stem_conv1(ZeBatch& batch, const ZeKernel& kernel,
                                       const ZeBuffer& input, const ZeBuffer& weight,
                                       const ZeBuffer& bias, const ZeBuffer& output,
                                       uint32_t width, uint32_t chunks);
}

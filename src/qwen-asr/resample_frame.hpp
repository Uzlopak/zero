#pragma once
#include "ze/batch.hpp"
namespace zero::asr {
// Fixed-rate overlap-save PCM16 framing probe. The output is [blocks,2048]
// FP32; indices outside the input recording are zero-filled.
[[nodiscard]] Status record_resample_frame(ZeBatch&,const ZeKernel&,const ZeBuffer& input,
                                           const ZeBuffer& output,uint32_t frames,uint32_t channels,
                                           uint32_t blocks,uint32_t advance,uint32_t preload);
}

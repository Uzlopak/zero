#pragma once
#include "ze/batch.hpp"
namespace zero::asr {
// Fixed-rate experimental fusion. Output uses the first PFFFT radix-4 layout;
// the caller owns both buffers through every recorded replay.
[[nodiscard]] Status record_resample_frame_radf4(ZeBatch&,const ZeKernel&,const ZeBuffer& input,
                                                const ZeBuffer& output,uint32_t frames,uint32_t channels,
                                                uint32_t blocks,uint32_t advance,uint32_t preload);
}

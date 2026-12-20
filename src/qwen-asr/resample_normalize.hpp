#pragma once
#include "ze/batch.hpp"
namespace zero::asr {
// Finite FP32 PCM only. Records clip-wide absolute max, then normalizes the
// waveform in place after the global reduction. Peak must not overlap it.
[[nodiscard]] Status record_resample_normalize(ZeBatch&,const ZeKernel& maximum,const ZeKernel& scale,
                                               const ZeBuffer& waveform,const ZeBuffer& peak,uint32_t count);
}

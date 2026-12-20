#pragma once
#include "ze/batch.hpp"
namespace zero::asr {
// Fixed 48 kHz probe: gather rounded-count samples from 2,048-point inverse
// blocks and append the ceil-length zero when required.
[[nodiscard]] Status record_resample_gather_48000(ZeBatch&,const ZeKernel&,const ZeBuffer& inverse,
                                                  const ZeBuffer& output,uint32_t blocks,uint32_t frames);
}

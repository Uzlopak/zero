#pragma once
#include "ze/batch.hpp"
namespace zero::asr {
// 44.1 kHz probe: direct polyphase reads from inverse blocks with five
// implicit leading zeros and 1,488 live samples per 2,048-sample block.
[[nodiscard]] Status record_resample_poly_blocks(ZeBatch&,const ZeKernel&,const ZeBuffer& inverse,
                                                const ZeBuffer& coefficients,const ZeBuffer& output,
                                                uint32_t blocks,uint32_t first,uint32_t count);
}

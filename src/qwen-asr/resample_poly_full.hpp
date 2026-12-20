#pragma once
#include "ze/batch.hpp"
namespace zero::asr {
// Fixed-rate experimental graph: emit rounded live output and the ceil-padding zero.
[[nodiscard]] Status record_resample_poly_full(ZeBatch&,const ZeKernel&,const ZeBuffer& inverse,
                                              const ZeBuffer& coefficients,const ZeBuffer& output,
                                              uint32_t blocks,uint32_t frames);
}

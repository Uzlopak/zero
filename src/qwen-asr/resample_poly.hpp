#pragma once
#include "ze/batch.hpp"
namespace zero::asr {
// Fixed 44.1 kHz PFFFT polyphase probe. Input is the continuous, preloaded
// filtered signal; output rows use absolute phase index `first + i`.
[[nodiscard]] Status record_resample_poly_44100(ZeBatch&, const ZeKernel&, const ZeBuffer& input,
                                                const ZeBuffer& coefficients, const ZeBuffer& output,
                                                uint32_t first, uint32_t count);
}

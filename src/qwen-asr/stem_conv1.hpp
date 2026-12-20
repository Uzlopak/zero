#pragma once
#include "ze/batch.hpp"

namespace zero::asr {
std::span<const uint16_t> stem_gelu();
// One chunk of FP32 mel [128,frames] to BF16 [width,64,480] with implicit
// right padding. The final chunk can use a narrower output including its halo.
[[nodiscard]] Status record_stem_conv1(ZeBatch&,const ZeKernel&,const ZeBuffer& mel,
    const ZeBuffer& weight,const ZeBuffer& bias,const ZeBuffer& gelu,const ZeBuffer& output,
    uint32_t frames,uint32_t start,uint32_t width);
}

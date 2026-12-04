#pragma once
#include "model_moe_capture.hpp"
#include "xmx_decode_real_weights.hpp"

namespace zero {
// Non-cryptographic identity of original bytes, outer scales and SiTU parameters.
uint64_t xmx_decode_weight_identity(const XmxDecodeRealWeights&);
[[nodiscard]] Status validate_xmx_decode_capture(const ModelMoeCapture&,
    const XmxDecodeRealWeights&,uint32_t physical_layer);
}

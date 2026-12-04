#pragma once
#include "gguf.hpp"
#include <array>

namespace zero {
struct XmxDecodeRealWeights {
  uint32_t experts;
  std::span<const uint8_t> raw;
  std::span<const float> gate_scale;
  std::array<float,3> parameters;
};
// Borrowed views; the GGUF mapping must outlive fixture construction.
[[nodiscard]] Result<XmxDecodeRealWeights> xmx_decode_real_weights(const GgufFile&,uint32_t layer);
}

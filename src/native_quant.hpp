#pragma once
#include "status.hpp"
#include <span>

namespace zero {
[[nodiscard]] Result<float> native_e4m3(uint8_t);
[[nodiscard]] Result<float> native_e8m0(uint8_t);
// Native SafeTensors rows; neither input uses the GGUF block/nibble layout.
[[nodiscard]] Status native_nvfp4_row(std::span<const uint8_t> packed,
    std::span<const uint8_t> scales, float amax, float denominator, std::span<float> output);
[[nodiscard]] Status native_mxfp8_row(std::span<const uint8_t> packed,
    std::span<const uint8_t> scales, std::span<float> output);
}

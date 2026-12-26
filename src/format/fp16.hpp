#pragma once
// FP16 as the model files store it.
#include <bit>
#include <cstdint>
#include <stdfloat>

namespace zero {
inline float fp16_value(uint16_t bits) { return float(std::bit_cast<std::float16_t>(bits)); }
}

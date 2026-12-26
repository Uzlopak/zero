#pragma once
// CPU reference of the draft screen's scoring (studio/screen*/screen*.cl), over the codes screen_fit gives.
#include "core/status.hpp"

#include <cstdint>
#include <span>

namespace zero {
// Approximate dot of every Q8_0 row of `raw` (output.size() rows of x.size() values) with x: 2-bit weights, int8
// activations per 32. A failed call leaves `output` as it was.
[[nodiscard]] Status screen_scores(std::span<const uint8_t> raw, std::span<const float> x,
    std::span<float> output);
}

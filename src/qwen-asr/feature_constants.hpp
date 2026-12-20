#pragma once
#include <array>
#include <vector>

namespace zero::asr {
// Fixed FP32 preprocessing constants captured from the pinned reference.
[[nodiscard]] std::array<float, 400> hann_window();
[[nodiscard]] std::vector<float> mel_filters();
}

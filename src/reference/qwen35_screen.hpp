#pragma once
// The draft screen: a 2-bit copy of Q8_0 output rows that ranks draft tokens.
// CPU reference of the draft screen kernels (shaders/qwen4/speculation/screen*.cl).
#include "core/status.hpp"

#include <array>
#include <cstdint>
#include <span>

namespace zero {
// One 32-weight group. Weight 16*h + 4*a + i has its code in codes[h], byte i,
// bits 2a..2a+1, so (codes[h] >> 2a) & 0x03030303 yields the four codes that
// meet activation word 4*h + a. Code c stands for (2c - 3) half steps.
struct ScreenBlock {
  std::array<uint32_t,2> codes{};
  uint16_t step=0;  // FP16 bits
};
// The step, of six candidates below peak/1.5, with the least squared error.
ScreenBlock qwen35_screen_fit(std::span<const float,32> weights);
float qwen35_screen_step(const ScreenBlock&);
int qwen35_screen_level(const ScreenBlock&, uint32_t weight);  // -3, -1, 1, 3
// Approximate dot of every Q8_0 row of `raw` (output.size() rows of x.size()
// values) with x: 2-bit weights, int8 activations per 32.
[[nodiscard]] Status qwen35_screen_scores(std::span<const uint8_t> raw, std::span<const float> x,
    std::span<float> output);
}

#pragma once
// sd.cpp's `cuda` RNG (Philox 4x32-10 with Box-Muller, as torch.cuda.randn), so a seed gives the same noise.
#include <cstdint>
#include <span>

namespace zero::qwen_image {
// Fills `out` with the first draw of the seed: element i uses counter {0, 0, i, 0}.
void philox_normal(uint64_t seed, std::span<float> out);
}

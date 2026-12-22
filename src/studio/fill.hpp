#pragma once
#include "studio/spec.hpp"
#include <cstddef>
#include <cstdint>
#include <random>

namespace zero {
// The next `words` 32-bit words of a generated buffer. `bf16` and `fp16` pack two finite, normal
// values of magnitude [1/16, 4) a word: no NaN or denormal, whose bits differ between CPU and GPU.
// `first` is the position of `out` in the buffer, in words, for fills with a layout.
void studio_fill(const StudioBuffer&, uint32_t* out, size_t words, std::mt19937&, size_t first=0);
}

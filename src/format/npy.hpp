#pragma once
// Reader of NumPy .npy arrays, the format stable-diffusion.cpp dumps its reference tensors in.
#include "core/status.hpp"
#include <cstdint>
#include <span>
#include <string>
#include <vector>

namespace zero {
// Shape is slowest dimension first. u1, i4, i8 and f4 values are widened or narrowed to float; integers must
// fit 24 bits, so that token ids stay exact.
struct NpyArray {
  std::vector<uint64_t> shape;
  std::vector<float> values;
};
[[nodiscard]] Result<NpyArray> parse_npy(std::span<const uint8_t> file);
[[nodiscard]] Result<NpyArray> read_npy(const std::string& path);
}

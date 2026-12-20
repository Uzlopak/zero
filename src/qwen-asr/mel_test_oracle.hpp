#pragma once
#include <bit>
#include <cmath>
#include <cstdint>
#include <limits>
#include <span>

namespace zero::asr::test {
inline float maximum(float a, float b) {
  if (std::isnan(a)) return b;
  if (std::isnan(b)) return a;
  if (a == 0.f && b == 0.f) return std::signbit(a) && std::signbit(b) ? -0.f : 0.f;
  return a >= b ? a : b;
}
inline uint32_t max_bits(std::span<const uint32_t> values) {
  float result = -std::numeric_limits<float>::infinity();
  for (auto bits : values) result = maximum(result, std::bit_cast<float>(bits));
  return std::bit_cast<uint32_t>(result);
}
inline uint32_t scale_bits(uint32_t input, uint32_t max_value) {
  const float floor = std::bit_cast<float>(max_value) - 8.f;
  const float value = maximum(std::bit_cast<float>(input), floor);
  return std::bit_cast<uint32_t>((value + 4.f) * 0.25f);
}
}

#pragma once
#include "status.hpp"
#include <span>
#include <vector>
namespace zero {
struct Int8ActivationPlanes {
  uint32_t planes{};
  // Q8_0 K32 groups, then planes, then 32 signed coefficients. Plane p
  // represents q * 2^(exponent[group] - 7*p), with nearest-even rounding.
  std::vector<int32_t> exponent;
  std::vector<int8_t> values;
};
[[nodiscard]] Result<Int8ActivationPlanes> split_int8_activations(std::span<const float>,uint32_t planes);
}

#include "moe_reference.hpp"

#include <cmath>

namespace zero {
bool moe_reference_tests() {
  const auto zero_fixture = make_fixture(1, 0);
  std::vector<float> result;
  moe_reference(zero_fixture, result);
  if (result.size() != zero_fixture.hidden || max_abs_error(result, zero_fixture.output) != 0.0f)
    return false;
  const auto asymmetric = make_fixture(4, 2);
  std::vector<float> first, second;
  moe_reference(asymmetric, first);
  moe_reference(asymmetric, second);
  if (first.size() != 4u * asymmetric.hidden || max_abs_error(first, second) != 0.0f)
    return false;
  for (float value : first) if (!std::isfinite(value)) return false;
  return max_abs_error(first, std::vector<float>(first.size(), 0.0f)) > 0.0f;
}

bool run_moe_reference_tests() { return moe_reference_tests(); }
} // namespace zero

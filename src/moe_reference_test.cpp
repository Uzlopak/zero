#include "moe_reference.hpp"
#include <algorithm>
#include <array>
#include <cmath>
#include <set>
#include <iostream>
#include <limits>
#include "test_support.hpp"

namespace zero {
bool moe_reference_tests() {
  MoEFixture fixture;
  fixture.router = {1, 2, 3, 4, 5, 6, 7, 8};
  std::array<float, 8> uploaded{};
  test_ok(copy_fixture_router(uploaded, fixture));
  test_require(std::ranges::equal(uploaded, fixture.router), "active benchmark must upload the final router row");
  const auto nan = std::numeric_limits<float>::quiet_NaN();
  for (auto value : {nan, std::numeric_limits<float>::infinity()}) {
    test_require(std::isinf(max_abs_error({value}, {1})) && std::isinf(max_abs_error({1}, {value})),
                 "parity must fail when either vector contains a nonfinite value");
  }
  std::vector<float> result;
  const auto zero = make_fixture(1, 0);
  moe_reference(zero, result);
  if (result.size() != zero.hidden || max_abs_error(result, std::vector<float>(result.size(), 0.0f)) != 0.0f) { std::cerr<<"zero\n"; return false; }
  const auto hot = make_fixture(1, 1);
  moe_reference(hot, result);
  if (hot.routed_experts.size() != 8 || hot.routed_experts[0] != 7 || distinct_experts(hot) != 8) {std::cerr<<"hot route "<<hot.routed_experts[0]<<" U "<<distinct_experts(hot)<<"\n";return false;}
  if (!std::isfinite(result[3]) || result[3] == 0.0f) {std::cerr<<"hot output "<<result[3]<<"\n";return false;}
  const auto asymmetric = make_fixture(4, 2);
  moe_reference(asymmetric, result);
  if (result.size() != 4u * asymmetric.hidden || distinct_experts(asymmetric) < 22) {std::cerr<<"asym U "<<distinct_experts(asymmetric)<<"\n";return false;}
  for (float value : result) if (!std::isfinite(value)) {std::cerr<<"asym nonfinite\n";return false;}
  std::vector<float> again;
  moe_reference(asymmetric, again);
  return max_abs_error(result, again) == 0.0f && max_abs_error(result, std::vector<float>(result.size(), 0.0f)) > 0.0f;
}
bool run_moe_reference_tests() { return moe_reference_tests(); }
} // namespace zero

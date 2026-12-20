#include "qwen-asr/feature_compare.hpp"
#include "core/test_support.hpp"

#include <array>
#include <algorithm>
#include <limits>
#include <vector>

int main() {
  using namespace zero;
  const std::array<float, 3> baseline{0.f, 1.f, -1.f};
  auto same = test_value(asr::compare_features(baseline, baseline));
  test_require(same.within_limits && same.bit_differences == 0 && same.max_abs == 0 && same.mean_abs == 0,
               "identical finite features pass exactly");
  test_require(!asr::compare_features(std::span(baseline).first(2), baseline), "reject mismatched shape");
  test_require(!asr::compare_features(std::span<const float>{}, std::span<const float>{}), "reject empty features");
  auto invalid = baseline;
  invalid[0] = std::numeric_limits<float>::quiet_NaN();
  test_require(!asr::compare_features(invalid, baseline) && !asr::compare_features(baseline, invalid),
               "reject nonfinite values in either array");
  invalid[0] = std::numeric_limits<float>::infinity();
  test_require(!asr::compare_features(invalid, baseline), "reject infinity");
  std::vector<float> expected(100, 0.f), actual(100, 0.f);
  actual[0] = 4.1e-5f;
  test_require(!test_value(asr::compare_features(actual, expected)).within_limits, "reject maximum error");
  std::fill(actual.begin(), actual.begin() + 11, 5.e-6f);
  test_require(!test_value(asr::compare_features(actual, expected)).within_limits, "reject mean error");
  std::fill(actual.begin(), actual.end(), 0.f);
  // Largest observed single-bin FFT difference in the multilingual calibration set.
  actual[0] = 3.15904617e-5f;
  const auto small = test_value(asr::compare_features(actual, expected));
  test_require(small.within_limits && small.bit_differences == 1, "bounded nonzero error passes");

  // An isolated weak FFT bin can have a larger FP32 delta yet feed the same BF16 encoder input.
  expected.resize(512);
  actual.resize(512);
  expected[0] = -0.512901425f;
  actual[0] = -0.512970209f;
  test_require(test_value(asr::compare_features(actual, expected)).within_limits, "identical encoder rounding");
  actual[0] = -0.51302f;
  test_require(!test_value(asr::compare_features(actual, expected)).within_limits, "cap even same-cast errors");
  expected[0] = 1.00388f;
  actual[0] = 1.00394f;
  test_require(!test_value(asr::compare_features(actual, expected)).within_limits, "different BF16 rounding");
}

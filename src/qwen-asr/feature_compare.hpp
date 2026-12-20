#pragma once
#include "core/status.hpp"
#include <cstddef>
#include <span>

namespace zero::asr {
struct FeatureComparison {
  double max_abs, mean_abs;
  size_t bit_differences;
  bool within_limits;
};
// Final FP32 log-mel vs Torch only. Calibration and exact transcript checks are in README.md.
constexpr double kFeatureMaxAbs = 4.e-5, kSameCastMaxAbs = 1.e-4, kFeatureMeanAbs = 5.e-7;
[[nodiscard]] Result<FeatureComparison> compare_features(std::span<const float> actual,
                                                          std::span<const float> expected);
}

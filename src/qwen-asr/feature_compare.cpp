#include "qwen-asr/feature_compare.hpp"
#include <bit>
#include <cmath>

namespace zero::asr {
namespace {
uint32_t encoder_bits(float value) {
  // Match the reference encoder's BF16 round-to-nearest, ties-to-even cast on finite inputs.
  const auto bits = std::bit_cast<uint32_t>(value);
  return (bits + 0x7fffu + ((bits >> 16) & 1u)) >> 16;
}
}
Result<FeatureComparison> compare_features(std::span<const float> actual, std::span<const float> expected) {
  if (actual.empty() || actual.size() != expected.size())
    return failure("ASR feature arrays must have the same nonzero size", ErrorCode::validation);
  FeatureComparison result{};
  bool peak_ok = true;
  double sum = 0;
  for (size_t i = 0; i < actual.size(); ++i) {
    if (!std::isfinite(actual[i]) || !std::isfinite(expected[i]))
      return failure("ASR feature comparison requires finite values", ErrorCode::validation);
    const double error = std::abs(double(actual[i]) - double(expected[i]));
    if (error > kFeatureMaxAbs &&
        (error > kSameCastMaxAbs || encoder_bits(actual[i]) != encoder_bits(expected[i])))
      peak_ok = false;
    if (error > result.max_abs) result.max_abs = error;
    sum += error;
    result.bit_differences += std::bit_cast<uint32_t>(actual[i]) != std::bit_cast<uint32_t>(expected[i]);
  }
  result.mean_abs = sum / double(actual.size());
  result.within_limits = peak_ok && result.mean_abs <= kFeatureMeanAbs;
  return result;
}
}

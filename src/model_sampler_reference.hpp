#pragma once
#include "model_sampling.hpp"
#include "test_support.hpp"

#include <algorithm>
#include <cmath>
#include <vector>

namespace zero {
// CPU reference for GpuSampler: the production nucleus() over temperature-scaled
// scores, then the inverse CDF of the kept tokens in token-ID order.
inline std::vector<double> reference_probabilities(std::span<const float> logits,
                                                   double temperature, double top_p) {
  const double peak = logits[size_t(test_value(model_cli_detail::greedy_token(logits)))];
  std::vector<float> scaled(logits.size());
  std::ranges::transform(logits, scaled.begin(),
      [&](float score) { return float((double(score) - peak) / temperature); });
  const auto kept = test_value(model_cli_detail::nucleus(scaled, top_p));
  std::vector<double> result(logits.size());
  for (size_t i = 0; i < result.size(); ++i) result[i] = kept.probability(int32_t(i));
  return result;
}
inline int32_t reference_draw(std::span<const double> probabilities, double uniform) {
  int32_t last = -1;
  for (size_t i = 0; i < probabilities.size(); ++i) {
    if (probabilities[i] == 0) continue;
    last = int32_t(i);
    if (uniform < probabilities[i]) break;
    uniform -= probabilities[i];
  }
  return last;
}
}

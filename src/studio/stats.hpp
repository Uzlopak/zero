#pragma once
#include <algorithm>
#include <cstddef>
#include <vector>

namespace zero {
// The value `q` (0 to 1) of the way through the sorted samples, to the nearest; 0 without samples.
inline double studio_quantile(std::vector<double> samples, double q) {
  if (samples.empty()) return 0;
  std::ranges::sort(samples);
  return samples[size_t(q*double(samples.size()-1)+0.5)];
}
// base[i] / other[i] of the same round: above 1, `other` is faster. Pairing cancels clock drift between rounds.
inline std::vector<double> studio_speedups(const std::vector<double>& base, const std::vector<double>& other) {
  std::vector<double> out;
  for (size_t i=0;i<std::min(base.size(),other.size());++i)
    if (other[i]>0) out.push_back(base[i]/other[i]);
  return out;
}
}

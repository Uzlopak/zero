#include "qwen4/speculation/qwen4_draft_rule.hpp"

#include <algorithm>
#include <cmath>

namespace zero {
// mtp_gate.cl takes the same bins.
int qwen4_draft_bin(float p) {
  if (std::isnan(p)) return -1;
  return p<0.30f?0:p<0.50f?1:p<0.70f?2:p<0.80f?3:p<0.90f?4:p<0.95f?5:p<0.99f?6:7;
}

float qwen4_draft_acceptance(float p) {
  const int bin=qwen4_draft_bin(p);
  return bin<0?0.f:qwen4_draft_rates[size_t(bin)];
}

bool qwen4_draft_keep(std::span<const float> probability, uint32_t j, float threshold) {
  if (j>=probability.size()) return false;
  float chance=1.f;
  for (uint32_t i=0;i<=j;++i) chance=chance*qwen4_draft_acceptance(probability[i]);
  return chance>=threshold;
}

void Qwen4DraftThreshold::observe(std::span<const float> probability, uint32_t accepted) {
  if (probability.empty()) return;
  constexpr double decay=0.97, low=0.9, high=1.1;
  double chance=1, expected=0;
  for (const float p:probability) {
    chance*=double(qwen4_draft_acceptance(p));
    expected+=chance;
  }
  observed_=observed_*decay+double(accepted);
  expected_=expected_*decay+expected;
  if (expected_<0.5) return;
  const double t=std::clamp((observed_/expected_-low)/(high-low),0.0,1.0);
  value_=base+float(t)*(floor-base);
}
}

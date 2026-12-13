#include "dflash2/width.hpp"

#include <algorithm>

namespace zero {
namespace {
constexpr double prior=4.0, decay=0.995;  // the confidence counts as four observations; old counts fade
// The confidence as a probability; NaN counts as none.
float probability(float confidence) { return confidence>0.0f?std::min(confidence,1.0f):0.0f; }
int bin_of(float c, int bins) { return std::min(int(c*float(bins)),bins-1); }
}

double Dflash2Width::rate(float confidence) const {
  const float c=probability(confidence);
  const int b=bin_of(c,bins);
  return (stayed_[size_t(b)]+prior*double(c))/(tried_[size_t(b)]+prior);
}

uint32_t Dflash2Width::choose(std::span<const float> confidence) const {
  double survival=1.0, tokens=1.0, best=1.0/verify_ms_;
  uint32_t width=0;
  for (uint32_t i=0;i<confidence.size();++i) {
    survival*=rate(confidence[i]);
    tokens+=survival;
    const double speed=tokens/(verify_ms_+row_ms_*double(i+1));
    if (speed>best) { best=speed; width=i+1; }
  }
  return width;
}

void Dflash2Width::observe(std::span<const float> confidence, uint32_t kept, uint32_t accepted) {
  for (uint32_t i=0;i<kept && i<=accepted && i<confidence.size();++i) {
    const size_t b=size_t(bin_of(probability(confidence[i]),bins));
    tried_[b]=tried_[b]*decay+1.0;
    stayed_[b]=stayed_[b]*decay+(i<accepted?1.0:0.0);
  }
}
}

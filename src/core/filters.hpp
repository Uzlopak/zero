#pragma once
#include <cstdint>
#include <map>
#include "core/advanced.hpp"

namespace zero {
struct SamplingFilters {
  uint32_t top_k=0;
  double min_p=0;
  std::map<uint32_t,float> bias;
  bool logprobs=false;
  uint32_t top_logprobs=0;
  AdvancedSampling advanced{};
  bool enabled() const { return advanced.enabled() || top_k || min_p>0 || !bias.empty() || logprobs; }
};
struct TokenProbability { uint32_t id; float logprob; };
}

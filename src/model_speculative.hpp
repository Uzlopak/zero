#pragma once

#include <cstdint>
#include <cstddef>
#include <optional>
#include <random>
#include <vector>

namespace zero {
class ModelRunner;

struct SpeculativeRound {
  std::vector<int32_t> tokens;
  size_t proposed = 0, accepted = 0;
  double draft_ms = 0, verify_ms = 0;
};

// The two caches contain the same committed prefix. pending is the last
// emitted token and has not been consumed by either cache yet.
SpeculativeRound speculate(ModelRunner&, uint32_t pending, uint32_t draft_tokens,
                           size_t vocab, std::optional<double> top_p, std::mt19937_64&);
}

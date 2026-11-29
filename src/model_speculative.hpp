#pragma once
#include "status.hpp"

#include <cstdint>
#include <cstddef>
#include <optional>
#include <random>
#include <span>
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
[[nodiscard]] Result<SpeculativeRound> speculate(ModelRunner&, uint32_t pending, uint32_t draft_tokens,
                           size_t vocab, std::optional<double> top_p, std::mt19937_64&);
[[nodiscard]] Result<SpeculativeRound> verify_ngram(ModelRunner&, uint32_t pending, std::span<const uint32_t> proposals,
                              size_t vocab, std::optional<double> top_p, std::mt19937_64&);
}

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
  size_t computed_drafts = 0;
  uint32_t target_width = 0;
  double draft_ms = 0, verify_ms = 0;
};

// The two caches contain the same committed prefix. pending is the last
// emitted token and has not been consumed by either cache yet.
[[nodiscard]] Result<SpeculativeRound> speculate(ModelRunner&, uint32_t pending, uint32_t draft_tokens,
                           size_t vocab, std::optional<double> top_p, std::mt19937_64&);
// Commits only the accepted inputs, matching speculate()/verify_ngram().
// Chat uses mtp_round() directly so it can also stop inside accepted prefixes.
[[nodiscard]] Result<SpeculativeRound> speculate_mtp(ModelRunner&,uint32_t pending,
    uint32_t maximum,size_t vocab);
// Feeds pending and its proposals, then returns the token the GPU selected after
// every accepted input: greedy, or drawn when the runner samples. The runner
// stays at the end of the verified batch; the caller rewinds to what it keeps.
[[nodiscard]] Result<std::vector<int32_t>> verify_selected(ModelRunner&, uint32_t pending,
    std::span<const uint32_t> proposals, size_t vocab);
[[nodiscard]] Result<SpeculativeRound> verify_ngram(ModelRunner&, uint32_t pending, std::span<const uint32_t> proposals,
                              size_t vocab, std::optional<double> top_p, std::mt19937_64&);
}

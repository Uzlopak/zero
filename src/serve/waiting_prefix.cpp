#include "serve/waiting_prefix.hpp"
#include <algorithm>

namespace zero::serve {

Result<std::optional<WaitingPrefixMatch>> waiting_prefix_producer(
    std::span<const WaitingPrefixPrompt> fifo, std::string_view follower_id, size_t minimum_usable) {
  if (follower_id.empty() || !minimum_usable)
    return failure("waiting prefix selection needs a request ID and a positive threshold");

  const auto follower = std::ranges::find(fifo, follower_id, &WaitingPrefixPrompt::request_id);
  if (follower == fifo.end()) return std::optional<WaitingPrefixMatch>{};
  if (std::ranges::find(follower + 1, fifo.end(), follower_id, &WaitingPrefixPrompt::request_id) != fifo.end())
    return failure("waiting prefix selection found duplicate follower IDs");
  if (!follower->eligible || follower->tokens.empty()) return std::optional<WaitingPrefixMatch>{};

  // The follower needs its final token for next-token selection.
  const auto follower_limit = std::min(follower->usable_limit, follower->tokens.size() - 1);
  if (follower_limit < minimum_usable) return std::optional<WaitingPrefixMatch>{};
  for (auto producer = fifo.begin(); producer != follower; ++producer) {
    if (!producer->eligible || producer->request_id.empty() || producer->scope != follower->scope) continue;
    const auto limit = std::min({follower_limit, producer->usable_limit, producer->tokens.size()});
    if (limit < minimum_usable) continue;

    const auto mismatch = std::ranges::mismatch(producer->tokens, follower->tokens);
    const auto common = static_cast<size_t>(mismatch.in1 - producer->tokens.begin());
    const auto usable = std::min(common, limit);
    if (usable >= minimum_usable)
      return WaitingPrefixMatch{static_cast<size_t>(producer - fifo.begin()), common, usable};
  }
  return std::optional<WaitingPrefixMatch>{};
}
}

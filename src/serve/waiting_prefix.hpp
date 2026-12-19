#pragma once
#include "core/status.hpp"
#include <cstddef>
#include <limits>
#include <span>

namespace zero::serve {
struct WaitingPrefixScope {
  uint64_t model_state;
  std::string_view name_space;
  bool operator==(const WaitingPrefixScope&) const = default;
};

struct WaitingPrefixPrompt {
  std::string_view request_id;
  std::span<const uint32_t> tokens;
  WaitingPrefixScope scope;
  size_t usable_limit = std::numeric_limits<size_t>::max();
  bool eligible = true;
};

struct WaitingPrefixMatch {
  size_t producer_index, common_tokens, usable_tokens;
};

// The caller bounds and owns the immutable FIFO view for the duration of this
// call. An eligible request supports any shared boundary within its usable
// limit. Recompute from a fresh view after cancellation or admission.
[[nodiscard]] Result<std::optional<WaitingPrefixMatch>> waiting_prefix_producer(
    std::span<const WaitingPrefixPrompt> fifo, std::string_view follower_id, size_t minimum_usable);
}

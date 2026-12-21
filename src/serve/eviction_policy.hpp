#pragma once
#include "core/status.hpp"
#include <cstddef>
#include <span>

namespace zero::serve {

enum class EvictionPolicy { global_lru, recent_session, recurrent_rebuild, saved_time_per_mib };

struct EvictionCandidate {
  // Monotonic timestamps in the same millisecond clock as EvictionOptions::now_ms.
  uint64_t last_used_ms{}, session_preference_until_ms{};
  // Observed reuse count for the entry or group.
  uint64_t hits{};
  // Bytes uniquely freed by evicting this entire candidate, which can represent a group.
  uint64_t reclaimable_bytes{};
  // All estimates must be finite and nonnegative. Refresh rebuild_ms when the retained ancestor changes.
  double rebuild_ms{}, replay_ms{}, restore_ms{};
  bool hard_pinned{};
  // A conversation-start anchor: chosen only when no other candidate is eligible.
  bool anchor{};
};

struct EvictionOptions {
  EvictionPolicy policy = EvictionPolicy::global_lru;
  uint64_t now_ms{}, age_scale_ms{};
  bool immediate_pressure = true;
};

// Selects the lowest retention priority. Ties go to older use, then input order.
// A session preference protects an entry within the LRU ordering until its
// expiry, while still allowing its selection if all eligible entries are preferred.
// For the cost policies, decay = 1 + idle_ms / age_scale_ms. Recurrent score is
// rebuild_ms / decay. Saved-time score is hits * max(0, replay_ms - restore_ms)
// / decay / reclaimable MiB. Use the recurrent policy on recurrent state and LRU for KV.
[[nodiscard]] Result<std::optional<size_t>> select_eviction(std::span<const EvictionCandidate>, EvictionOptions);

}

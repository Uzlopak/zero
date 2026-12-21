#include "serve/eviction_policy.hpp"
#include <algorithm>
#include <cmath>
#include <tuple>

namespace zero::serve {
namespace {
constexpr uint64_t kBytesPerMiB = 1u << 20;

bool valid_cost(double ms) {
  return std::isfinite(ms) && ms >= 0.0;
}
}

Result<std::optional<size_t>> select_eviction(std::span<const EvictionCandidate> candidates, EvictionOptions options) {
  using enum EvictionPolicy;
  const auto policy = options.policy;
  if (policy != global_lru && policy != recent_session && policy != recurrent_rebuild && policy != saved_time_per_mib)
    return failure("unknown eviction policy");
  const bool aged = policy == recurrent_rebuild || policy == saved_time_per_mib;
  if (aged && !options.age_scale_ms) return failure("eviction age scale must be positive");

  std::optional<size_t> victim;
  std::tuple<bool, bool, long double, uint64_t> best{};
  for (size_t i = 0; i < candidates.size(); ++i) {
    const auto& candidate = candidates[i];
    if (candidate.last_used_ms > options.now_ms)
      return failure("future last-use time for eviction candidate " + std::to_string(i));
    if (!valid_cost(candidate.rebuild_ms) || !valid_cost(candidate.replay_ms) || !valid_cost(candidate.restore_ms))
      return failure("invalid cost estimate for eviction candidate " + std::to_string(i));

    if (candidate.hard_pinned || (options.immediate_pressure && !candidate.reclaimable_bytes)) continue;

    const auto idle = options.now_ms - candidate.last_used_ms;
    // Widen before weighting so finite double costs and 64-bit counts can be compared.
    const auto decay = aged ? 1.0L + static_cast<long double>(idle) / options.age_scale_ms : 1.0L;
    bool preferred = false;
    long double score = 0.0L;
    switch (policy) {
      case global_lru: break;
      case recent_session:
        preferred = candidate.session_preference_until_ms > options.now_ms;
        break;
      case recurrent_rebuild:
        score = candidate.rebuild_ms / decay;
        break;
      case saved_time_per_mib: {
        const auto avoided = std::max(0.0L, static_cast<long double>(candidate.replay_ms) - candidate.restore_ms);
        score = avoided * candidate.hits / decay;
        // Outside immediate pressure, compare zero-yield entries only after entries with physical yield.
        preferred = !candidate.reclaimable_bytes;
        if (candidate.reclaimable_bytes) score *= static_cast<long double>(kBytesPerMiB) / candidate.reclaimable_bytes;
        break;
      }
    }
    if (!std::isfinite(score)) return failure("eviction score exceeds numeric range for candidate " + std::to_string(i));

    const auto priority = std::tuple{candidate.anchor, preferred, score, candidate.last_used_ms};
    if (!victim || priority < best) {
      victim = i;
      best = priority;
    }
  }
  return victim;
}
}

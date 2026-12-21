#include "serve/eviction_policy.hpp"
#include "core/test_support.hpp"
#include <array>
#include <limits>

namespace {
using namespace zero;
using namespace zero::serve;
using enum EvictionPolicy;

constexpr uint64_t kMiB = 1u << 20;
constexpr EvictionOptions options(EvictionPolicy policy) { return {policy, 1000, 100, true}; }

void check_scan_and_session_preference() {
  const std::array candidates{
      EvictionCandidate{.last_used_ms = 100, .session_preference_until_ms = 1100, .hits = 12, .reclaimable_bytes = kMiB},
      EvictionCandidate{.last_used_ms = 930, .reclaimable_bytes = kMiB},
      EvictionCandidate{.last_used_ms = 970, .reclaimable_bytes = kMiB},
  };
  test_require(test_value(select_eviction(candidates, options(global_lru))) == 0, "LRU evicts the oldest entry");
  auto session = options(recent_session);
  test_require(test_value(select_eviction(candidates, session)) == 1, "recently resumed branch survives a scan");
  test_require(test_value(select_eviction(std::span(candidates).first(1), session)) == 0, "preference is a soft tie class");
  session.now_ms = 1100;
  test_require(test_value(select_eviction(candidates, session)) == 0, "session preference expires at its deadline");

  auto shifted = candidates;
  shifted[1].session_preference_until_ms = 1200;
  test_require(test_value(select_eviction(shifted, session)) == 0, "preference follows the branches now returning");
}

void check_rebuild_cost() {
  std::array candidates{
      EvictionCandidate{.last_used_ms = 100, .reclaimable_bytes = kMiB, .rebuild_ms = 100},
      EvictionCandidate{.last_used_ms = 900, .reclaimable_bytes = kMiB, .rebuild_ms = 4},
  };
  test_require(test_value(select_eviction(candidates, options(recurrent_rebuild))) == 1, "cheap recurrent snapshot leaves first");
  candidates[1].rebuild_ms = 40;
  test_require(test_value(select_eviction(candidates, options(recurrent_rebuild))) == 0,
               "a change in retained ancestor cost changes the victim");
  candidates[1].rebuild_ms = candidates[0].rebuild_ms;
  test_require(test_value(select_eviction(candidates, options(recurrent_rebuild))) == 0, "unused recurrent state ages");
}

void check_saved_time_and_group_yield() {
  std::array candidates{
      EvictionCandidate{.last_used_ms = 900, .hits = 8, .reclaimable_bytes = kMiB, .replay_ms = 12, .restore_ms = 2},
      EvictionCandidate{.last_used_ms = 900, .hits = 1, .reclaimable_bytes = kMiB, .replay_ms = 12, .restore_ms = 2},
      EvictionCandidate{.last_used_ms = 900, .hits = 8, .replay_ms = 12, .restore_ms = 2},
  };
  const auto saved = options(saved_time_per_mib);
  test_require(test_value(select_eviction(candidates, saved)) == 1, "frequently reused state survives a one-off entry");
  candidates[2].reclaimable_bytes = 16 * kMiB;
  test_require(test_value(select_eviction(candidates, saved)) == 2, "shared group is ranked by its actual collective yield");
  candidates[2].hard_pinned = true;
  test_require(test_value(select_eviction(candidates, saved)) == 1, "pinned group cannot be selected");
  candidates[0].restore_ms = 13;
  test_require(test_value(select_eviction(candidates, saved)) == 0, "no benefit when restore costs exceed avoided replay");
  candidates[0].restore_ms = 2;
  candidates[0].hits = 1;
  candidates[0].last_used_ms = 800;
  test_require(test_value(select_eviction(candidates, saved)) == 0, "idle time reduces expected reuse");
}

void check_eligibility_and_ties() {
  std::array candidates{
      EvictionCandidate{.last_used_ms = 10, .reclaimable_bytes = 0},
      EvictionCandidate{.last_used_ms = 20, .reclaimable_bytes = kMiB, .hard_pinned = true},
  };
  for (const auto policy : {global_lru, recent_session, recurrent_rebuild, saved_time_per_mib}) {
    auto selection = options(policy);
    test_require(!test_value(select_eviction({}, selection)), "empty input");
    test_require(!test_value(select_eviction(candidates, selection)), "no eligible victim under immediate pressure");
    selection.immediate_pressure = false;
    test_require(test_value(select_eviction(candidates, selection)) == 0, "zero-yield entry is eligible for optional cleanup");
  }

  candidates[0] = {.last_used_ms = 900, .reclaimable_bytes = kMiB};
  candidates[1] = {.last_used_ms = 800, .reclaimable_bytes = kMiB};
  test_require(test_value(select_eviction(candidates, options(saved_time_per_mib))) == 1, "score ties choose the oldest entry");
  candidates[1].last_used_ms = candidates[0].last_used_ms;
  test_require(test_value(select_eviction(candidates, options(saved_time_per_mib))) == 0, "remaining ties choose the first entry");
}

void check_anchor_last() {
  for (const auto policy : {global_lru, recent_session, recurrent_rebuild, saved_time_per_mib}) {
    // The anchor is the oldest, cheapest and least reused: every policy would pick it first without the flag.
    std::array candidates{
        EvictionCandidate{.last_used_ms = 100, .reclaimable_bytes = kMiB, .anchor = true},
        EvictionCandidate{.last_used_ms = 900, .hits = 9, .reclaimable_bytes = kMiB, .rebuild_ms = 500, .replay_ms = 500},
        EvictionCandidate{.last_used_ms = 950, .hits = 9, .reclaimable_bytes = kMiB, .rebuild_ms = 500, .replay_ms = 500},
    };
    test_require(test_value(select_eviction(candidates, options(policy))) == 1, "an anchor is not chosen while others remain");
    candidates[1].hard_pinned = candidates[2].hard_pinned = true;
    test_require(test_value(select_eviction(candidates, options(policy))) == 0, "an anchor is chosen when nothing else is eligible");
    candidates[0].anchor = candidates[2].anchor = true;
    candidates[2].hard_pinned = false;
    test_require(test_value(select_eviction(candidates, options(policy))) == 0, "anchors keep the policy order among themselves");
  }
}

void check_extremes_and_invalid_inputs() {
  constexpr double max = std::numeric_limits<double>::max();
  constexpr uint64_t largest = std::numeric_limits<uint64_t>::max();
  std::array candidates{
      EvictionCandidate{.last_used_ms = largest - 2, .hits = largest, .reclaimable_bytes = 1, .rebuild_ms = max, .replay_ms = max},
      EvictionCandidate{.last_used_ms = largest - 1, .hits = largest, .reclaimable_bytes = 2, .rebuild_ms = max, .replay_ms = max},
  };
  auto extreme = EvictionOptions{saved_time_per_mib, largest, 10, true};
  test_require(test_value(select_eviction(candidates, extreme)) == 1, "finite inputs whose naive double product overflows");
  extreme.policy = global_lru;
  test_require(test_value(select_eviction(candidates, extreme)) == 0, "last-use order stays distinct near integer limits");

  candidates[0].last_used_ms = 1001;
  candidates[1].last_used_ms = 100;
  const auto invalid = [&](EvictionOptions input) {
    const auto selection = select_eviction(candidates, input);
    test_require(!selection && selection.error().code == ErrorCode::invalid_argument, "invalid input must return a checked error");
  };
  invalid(options(global_lru));
  candidates[0].last_used_ms = 1000;
  candidates[0].rebuild_ms = std::numeric_limits<double>::quiet_NaN();
  invalid(options(recurrent_rebuild));
  candidates[0].rebuild_ms = 0;
  candidates[0].replay_ms = std::numeric_limits<double>::infinity();
  invalid(options(saved_time_per_mib));
  candidates[0].replay_ms = 0;
  candidates[0].restore_ms = -1;
  invalid(options(saved_time_per_mib));
  candidates[0].restore_ms = 0;
  invalid({saved_time_per_mib, 1000, 0, true});
  invalid({static_cast<EvictionPolicy>(255), 1000, 10, true});
}
}

int main() {
  check_scan_and_session_preference();
  check_rebuild_cost();
  check_saved_time_and_group_yield();
  check_eligibility_and_ties();
  check_anchor_last();
  check_extremes_and_invalid_inputs();
}

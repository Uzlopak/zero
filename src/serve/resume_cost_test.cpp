#include "serve/resume_cost.hpp"
#include "core/test_support.hpp"
#include <array>
#include <limits>

namespace {
using namespace zero;
using namespace zero::serve;
using enum ResumeSource;
using enum ResumePolicy;

constexpr ResumeCandidate candidate(size_t slot, ResumeSource source, size_t matched, size_t usable,
                                    ResumeCosts costs = {0, 0, 1}) {
  return {.slot = slot, .source = source, .matched = matched, .usable = usable, .costs = costs};
}

ResumeChoice choose(std::span<const ResumeCandidate> candidates, ResumePolicy policy,
                    double noise = 0, size_t prompt = 5000) {
  const auto picked = test_value(choose_resume(candidates, prompt, policy, noise));
  test_require(picked.has_value(), "a route is available");
  return *picked;
}

void usable_boundaries() {
  std::array candidates{candidate(0, cold, 4000, 0), candidate(1, live, 3000, 3000)};
  test_require(choose(candidates, longest_usable).index == 1, "a token match past the fork cannot resume");
  test_require(choose(candidates, estimated_time).index == 1, "live continuation avoids replay");

  candidates[0] = candidate(0, live, 5000, 5000);
  test_require(choose(candidates, longest_usable).index == 1, "a full-prompt boundary cannot skip final evaluation");
  candidates[0].usable = 4999;
  const auto route = choose(candidates, estimated_time);
  test_require(route.index == 0 && route.prefill_tokens == 1 && route.estimated_cost == 1,
               "an exact token match still evaluates the final prompt token");
}

void restore_costs() {
  std::array candidates{candidate(0, live, 3000, 3000),
                        candidate(1, local, 4000, 4000, {300, 850, 1})};
  test_require(choose(candidates, longest_usable).index == 1, "longest policy selects a longer usable checkpoint");
  test_require(choose(candidates, estimated_time).index == 0, "park and restore can cost more than saved prefill");
  candidates[1].costs.restore = 600;
  test_require(choose(candidates, estimated_time).index == 1, "cheaper switching can favor a checkpoint");
  candidates[1].costs.restore = 699;
  test_require(choose(candidates, estimated_time, 1).index == 0, "live continuation wins within measured noise");
  test_require(choose(candidates, estimated_time, 0.5).index == 1, "savings outside measured noise justify switching");
  candidates[1].costs.restore = 700;
  test_require(choose(candidates, estimated_time).index == 0, "live continuation wins an exact tie");
}

void busy_and_stale() {
  std::array candidates{candidate(0, live, 4700, 4700), candidate(1, live, 3000, 3000),
                        candidate(2, shared, 4000, 4000, {50, 100, 1})};
  candidates[0].busy = true;
  test_require(choose(candidates, estimated_time).index == 2,
               "a completed shared snapshot can resume on an idle destination while its owner is busy");
  candidates[2].eligible = false;
  test_require(choose(candidates, estimated_time).index == 1, "rescoring after eviction falls back to live");
  candidates[1].busy = true;
  test_require(!test_value(choose_resume(candidates, 5000, estimated_time, 0)),
               "no route is returned when destinations are busy or state is stale");
}

void explicit_priority() {
  constexpr auto nan = std::numeric_limits<double>::quiet_NaN();
  std::array candidates{candidate(0, live, 4900, 4900), candidate(1, explicit_file, 2500, 2500, {0, nan, 1}),
                        candidate(2, explicit_file, 2600, 2600)};
  test_require(choose(candidates, estimated_time).index == 2, "largest matching explicit restore takes priority");
  candidates[2].eligible = false;
  const auto route = choose(candidates, estimated_time);
  test_require(route.index == 1 && !route.estimated_cost, "explicit restore priority survives an unknown cost");
  candidates[1].busy = true;
  test_require(choose(candidates, longest_usable).index == 0, "unavailable explicit restores leave automatic state eligible");
}

void invalid_and_ties() {
  constexpr auto infinity = std::numeric_limits<double>::infinity();
  constexpr auto huge = std::numeric_limits<double>::max();
  std::array candidates{candidate(9, disk, 3500, 3500, {0, infinity, 1}),
                        candidate(4, local, 3500, 3500, {0, 5, 1}),
                        candidate(1, live, 3000, 3000)};
  candidates[1].last_used = 8;
  test_require(choose(candidates, estimated_time).index == 0, "missing calibration falls back to usable prefix and LRU");
  candidates[0].last_used = 8;
  test_require(choose(candidates, estimated_time).index == 1, "slot index breaks remaining fallback ties");
  candidates[0].costs = {-1, 0, 1};
  test_require(choose(candidates, estimated_time).index == 1, "negative costs trigger deterministic fallback");
  candidates[0].costs = {0, 0, huge};
  test_require(choose(candidates, estimated_time).index == 1, "overflowing estimates trigger deterministic fallback");
  candidates[0].matched = 3499;
  candidates[1].matched = 5001;
  test_require(choose(candidates, estimated_time).index == 2, "inconsistent prefix and prompt boundaries are ineligible");
  test_require(!choose_resume(candidates, 0, estimated_time, 0), "an empty prompt is invalid");
  test_require(!choose_resume(candidates, 5000, estimated_time, infinity), "noise must be finite");
  test_require(!choose_resume(candidates, 5000, estimated_time, -1), "noise must be nonnegative");
}
}

int main() {
  ResumeTiming timing{.token_ms=1.5,.local_ms=3,.shared_ms=4,.noise_ms=0.2,.park_ms=1};
  test_require(test_value(select_restore(3200,3000,3001,3002,timing))==0,"live beats both marginal restores");
  test_require(test_value(select_restore(3200,3000,3010,3020,timing))==3020,"use a longer shared checkpoint");
  timing.shared_ms=30;
  test_require(test_value(select_restore(3200,3000,3010,3020,timing))==3010,"prefer local if shared copies cost more");
  ResumeTiming batched{.token_ms=1.5,.local_ms=3,.shared_ms=4,.noise_ms=0.5,
                       .batch_width=8,.exact_ms=38,.selection_ms=46,.batch_setup_ms=100};
  test_require(test_value(select_restore(272,255,256,0,batched))==0,"live suffix fills two complete batches");
  test_require(test_value(select_restore(273,255,256,0,batched))==256,"one more token makes the checkpoint faster");
  test_require(test_value(select_restore(257,255,0,256,batched))==256,"final selection skips all prefill batches");
  usable_boundaries();
  restore_costs();
  busy_and_stale();
  explicit_priority();
  invalid_and_ties();
}

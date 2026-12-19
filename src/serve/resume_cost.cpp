#include "serve/resume_cost.hpp"
#include <array>
#include <cmath>
#include <tuple>

namespace zero::serve {
namespace {
bool eligible(const ResumeCandidate& candidate, size_t prompt_tokens) {
  if (!candidate.eligible || candidate.busy || candidate.matched > prompt_tokens ||
      candidate.usable > candidate.matched || candidate.usable >= prompt_tokens)
    return false;
  switch (candidate.source) {
    case ResumeSource::cold: return candidate.usable == 0;
    case ResumeSource::live:
    case ResumeSource::local:
    case ResumeSource::shared:
    case ResumeSource::disk:
    case ResumeSource::explicit_file: return candidate.usable > 0;
  }
  return false;
}

bool valid_cost(double cost) {
  return std::isfinite(cost) && cost >= 0;
}

std::optional<double> estimate(const ResumeCosts& costs, size_t prefill_tokens) {
  if (!costs.prefill_per_token || !valid_cost(costs.park) || !valid_cost(costs.restore) ||
      !valid_cost(*costs.prefill_per_token) || !valid_cost(costs.prefill_fixed))
    return {};
  const double total = costs.park + costs.restore + costs.prefill_fixed +
                       *costs.prefill_per_token * static_cast<double>(prefill_tokens);
  if (!valid_cost(total)) return {};
  return total;
}

bool prefer_longest(const ResumeCandidate& candidate, const ResumeCandidate& current) {
  if (candidate.usable != current.usable) return candidate.usable > current.usable;
  if ((candidate.source == ResumeSource::live) != (current.source == ResumeSource::live))
    return candidate.source == ResumeSource::live;
  if (candidate.source==ResumeSource::live && candidate.same_session!=current.same_session)
    return candidate.same_session;
  return std::tie(candidate.last_used, candidate.slot, candidate.source)
      < std::tie(current.last_used, current.slot, current.source);
}

bool prefer_explicit(const ResumeCandidate& candidate, const ResumeCandidate& current) {
  if (candidate.matched != current.matched) return candidate.matched > current.matched;
  return prefer_longest(candidate, current);
}

bool prefer_cost(const ResumeChoice& candidate, const ResumeChoice& current,
                 std::span<const ResumeCandidate> candidates) {
  if (*candidate.estimated_cost != *current.estimated_cost)
    return *candidate.estimated_cost < *current.estimated_cost;
  return prefer_longest(candidates[candidate.index], candidates[current.index]);
}
}

ResumeCosts ResumeTiming::costs(ResumeSource source,size_t boundary,size_t prompt) const {
  ResumeCosts result{source==ResumeSource::live?0:park_ms,0,token_ms};
  const auto tokens=static_cast<double>(boundary);
  if(source==ResumeSource::local) result.restore=local_ms+tokens*local_per_token;
  if(source==ResumeSource::shared) result.restore=shared_ms+tokens*shared_per_token;
  if(batch_width && boundary<prompt) {
    // Text generation selects on the last row. Only the leading remainder
    // of the preceding feed runs as exact rows before batched projections.
    const size_t feed=prompt-boundary-1, exact=feed%batch_width;
    result.prefill_per_token=0;
    result.prefill_fixed=selection_ms+static_cast<double>(exact)*exact_ms;
    if(feed>exact) result.prefill_fixed+=batch_setup_ms+static_cast<double>(feed-exact)*token_ms;
  }
  return result;
}

Result<size_t> select_restore(size_t prompt,size_t live,size_t local,size_t shared,const ResumeTiming& timing) {
  const auto option=[&](ResumeSource source,size_t n) {
    return ResumeCandidate{0,source,n,n,timing.costs(source,n,prompt)};
  };
  const std::array candidates{option(live?ResumeSource::live:ResumeSource::cold,live),
                              option(ResumeSource::local,local),option(ResumeSource::shared,shared)};
  ZERO_ASSIGN(choice,choose_resume(candidates,prompt,ResumePolicy::estimated_time,timing.noise_ms));
  if(!choice) return failure("no valid resume boundary",ErrorCode::internal);
  return choice->index ? candidates[choice->index].usable : size_t{0};
}

Result<std::optional<ResumeChoice>> choose_resume(std::span<const ResumeCandidate> candidates,
    size_t prompt_tokens, ResumePolicy policy, double noise) {
  if (!prompt_tokens) return failure("resume routing needs a nonempty prompt");
  if (!valid_cost(noise)) return failure("resume routing noise must be finite and nonnegative");
  if (policy != ResumePolicy::longest_usable && policy != ResumePolicy::estimated_time)
    return failure("unknown resume routing policy");

  std::optional<size_t> explicit_index, longest;
  std::optional<ResumeChoice> cheapest, cheapest_live;
  bool estimates_complete = true;
  const auto make_choice = [&](size_t index) {
    const auto& candidate = candidates[index];
    const auto remaining = prompt_tokens - candidate.usable;
    return ResumeChoice{index, remaining, estimate(candidate.costs, remaining)};
  };
  for (size_t i = 0; i < candidates.size(); ++i) {
    const auto& candidate = candidates[i];
    if (!eligible(candidate, prompt_tokens)) continue;
    if (candidate.source == ResumeSource::explicit_file) {
      if (!explicit_index || prefer_explicit(candidate, candidates[*explicit_index])) explicit_index = i;
      continue;
    }
    if (!longest || prefer_longest(candidate, candidates[*longest])) longest = i;
    if (policy == ResumePolicy::longest_usable) continue;

    const auto route = make_choice(i);
    if (!route.estimated_cost) {
      estimates_complete = false;
      continue;
    }
    if (!cheapest || prefer_cost(route, *cheapest, candidates)) cheapest = route;
    if (candidate.source == ResumeSource::live && (!cheapest_live || prefer_cost(route, *cheapest_live, candidates)))
      cheapest_live = route;
  }

  if (explicit_index) return make_choice(*explicit_index);
  if (estimates_complete && cheapest) {
    // Measure noise against the global minimum so ties do not chain through
    // increasingly expensive routes as candidate order changes.
    if (cheapest_live && *cheapest_live->estimated_cost - *cheapest->estimated_cost <= noise)
      return cheapest_live;
    return cheapest;
  }
  if (longest) return make_choice(*longest);
  return std::optional<ResumeChoice>{};
}
}

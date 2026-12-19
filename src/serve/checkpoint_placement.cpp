#include "serve/checkpoint_placement.hpp"
#include <algorithm>

namespace zero::serve {
namespace {
bool includes(std::span<const size_t> positions, size_t position) {
  return std::ranges::find(positions, position) != positions.end();
}

bool optional_only(const SavedCheckpoint& checkpoint) {
  const auto& reasons = checkpoint.reasons;
  return reasons.near_tail && !reasons.fork && !reasons.turn_end;
}

void sort_unique(std::vector<size_t>& positions) {
  std::ranges::sort(positions);
  const auto duplicates = std::ranges::unique(positions);
  positions.erase(duplicates.begin(), duplicates.end());
}
}

Result<CheckpointResume> latest_checkpoint(ResumeCoverage coverage) {
  if (coverage.matching_tokens > coverage.prompt_tokens)
    return failure("matching token count exceeds prompt length");

  const size_t matching_kv = std::min(coverage.matching_tokens, coverage.kv_tokens);
  const size_t final_limit = coverage.prompt_tokens -
      size_t(coverage.reevaluate_final_token && coverage.prompt_tokens != 0);
  const size_t limit = std::min(matching_kv, final_limit);

  size_t usable = 0;
  for (const size_t position : coverage.recurrent) {
    if (position > usable && position <= limit &&
        (!coverage.auxiliary || includes(*coverage.auxiliary, position)))
      usable = position;
  }
  return CheckpointResume{matching_kv, usable, coverage.matching_tokens - usable,
                         usable == coverage.prompt_tokens};
}

Result<CheckpointPlacement> plan_checkpoint(CaptureBoundary boundary,
    std::span<const size_t> observed_forks, std::span<const SavedCheckpoint> saved, bool under_pressure) {
  const auto [position, prompt_tokens, chunk_begin, turn_end] = boundary;
  if (chunk_begin && (*chunk_begin >= position || position > prompt_tokens))
    return failure("invalid completed prefill chunk");

  CheckpointPlacement plan{};
  const auto at = [&](size_t p) { return std::ranges::find(saved, p, &SavedCheckpoint::position); };
  for (const size_t fork : observed_forks) {
    if (fork && fork < position && at(fork) == saved.end()) plan.deferred_forks.push_back(fork);
  }
  sort_unique(plan.deferred_forks);

  const CaptureReasons reasons{position != 0 && includes(observed_forks, position), position != 0 && turn_end, false};
  if (const auto current = at(position); current != saved.end()) {
    plan.add_to_saved.fork = reasons.fork && !current->reasons.fork;
    plan.add_to_saved.turn_end = reasons.turn_end && !current->reasons.turn_end;
  } else {
    plan.capture = reasons;
    if (chunk_begin && position < prompt_tokens && !reasons.fork && !reasons.turn_end && !under_pressure &&
        prompt_tokens - position <= position - *chunk_begin &&
        std::ranges::none_of(saved, optional_only))
      plan.capture.near_tail = true;
  }

  if (under_pressure) {
    for (const auto& checkpoint : saved) {
      // A late observation can establish that a retained tail is already a useful fork.
      if (optional_only(checkpoint) && !checkpoint.in_use &&
          !includes(observed_forks, checkpoint.position) && !(turn_end && checkpoint.position == position))
        plan.discard_optional.push_back(checkpoint.position);
    }
    sort_unique(plan.discard_optional);
  }
  return plan;
}
}

#pragma once
#include "core/status.hpp"
#include <cstddef>
#include <span>
#include <vector>

namespace zero::serve {

// Positions are consumed-token counts. Supply only completed state from the
// compatible token history. Each recurrent and auxiliary snapshot is exact at its position.
struct ResumeCoverage {
  size_t prompt_tokens, matching_tokens, kv_tokens;
  std::span<const size_t> recurrent;
  // A disengaged span means this model has no required auxiliary state.
  std::optional<std::span<const size_t>> auxiliary;
  bool reevaluate_final_token;
};

struct CheckpointResume {
  size_t matching_kv, usable, replay;
  bool fully_restored;
};

[[nodiscard]] Result<CheckpointResume> latest_checkpoint(ResumeCoverage);

struct CaptureBoundary {
  size_t position, prompt_tokens;
  // Present only at an actual completed prefill chunk on this history.
  std::optional<size_t> chunk_begin;
  bool turn_end;
};

struct CaptureReasons {
  bool fork{}, turn_end{}, near_tail{};
  bool operator==(const CaptureReasons&) const = default;
};

struct SavedCheckpoint {
  size_t position;
  CaptureReasons reasons;
  bool in_use;
};

struct CheckpointPlacement {
  CaptureReasons capture;
  // A saved checkpoint at the current position may gain a reason without another capture.
  CaptureReasons add_to_saved;
  std::vector<size_t> deferred_forks, discard_optional;
};

// Called only while exact state is available at the completed boundary. Pass
// known observations and checkpoints for this path, with one entry per saved position.
// A deferred fork requires replay to its exact boundary before it can be saved.
[[nodiscard]] Result<CheckpointPlacement> plan_checkpoint(CaptureBoundary,
    std::span<const size_t> observed_forks, std::span<const SavedCheckpoint> saved, bool under_pressure);
}

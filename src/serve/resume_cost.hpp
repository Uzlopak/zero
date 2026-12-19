#pragma once
#include "core/status.hpp"
#include <cstddef>
#include <span>

namespace zero::serve {
enum class ResumeSource { live, local, shared, disk, cold, explicit_file };
enum class ResumePolicy { token_match, longest_usable, estimated_time };

struct ResumeCosts {
  double park = 0, restore = 0;
  std::optional<double> prefill_per_token;
  double prefill_fixed=0;
};

// Supply calibration only for the measured model, backend and KV layout.
struct ResumeTiming {
  double token_ms,local_ms,shared_ms,noise_ms,park_ms=0;
  double local_per_token=0,shared_per_token=0;
  size_t batch_width=0;
  double exact_ms=0,selection_ms=0,batch_setup_ms=0;
  [[nodiscard]] ResumeCosts costs(ResumeSource source,size_t boundary,size_t prompt) const;
};

// Re-score the actual boundaries while the scheduler owns the model.
[[nodiscard]] Result<size_t> select_restore(size_t prompt,size_t live,size_t local,size_t shared,
                                            const ResumeTiming& timing);

struct ResumeCandidate {
  size_t slot;
  ResumeSource source;
  size_t matched, usable;
  ResumeCosts costs;
  uint64_t last_used = 0;
  bool busy = false, eligible = true, same_session = false;
};

struct ResumeChoice {
  size_t index;
  size_t prefill_tokens;
  std::optional<double> estimated_cost;
};

// Busy applies to the destination slot. The caller verifies identity, availability
// and the usable boundary in its snapshot, then revalidates the choice before use.
// Usable state must end before the final prompt token. Costs and noise use the
// same time unit. Missing automatic estimates fall back to longest usable state.
[[nodiscard]] Result<std::optional<ResumeChoice>> choose_resume(std::span<const ResumeCandidate> candidates,
    size_t prompt_tokens, ResumePolicy policy, double noise);
}

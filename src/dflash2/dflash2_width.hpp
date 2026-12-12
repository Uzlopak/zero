// The width of a DFlash 2 verify step, chosen from the walk's per-draft confidences (vLLM's adaptive verification, granit's
// cumulative-probability rule).
// Host policy over numbers the drafter already read back; the tokens it verifies are checked by the target either way.
#pragma once
#include <array>
#include <cstdint>
#include <span>

namespace zero {
class Dflash2Width {
 public:
  // How many of the drafts to verify: k maximising the expected tokens per millisecond,
  // (1 + sum of the first k survival probabilities) / (verify_ms + row_ms * k); 0 is a plain step.
  [[nodiscard]] uint32_t choose(std::span<const float> confidence) const;
  // What verification kept: drafts 0 .. accepted - 1 stayed, draft `accepted` (if verified) did not; later ones were not reached.
  void observe(std::span<const float> confidence, uint32_t kept, uint32_t accepted);

 private:
  static constexpr int bins=10;
  [[nodiscard]] double rate(float confidence) const;
  std::array<double,bins> tried_{}, stayed_{};
  double verify_ms_=43.0, row_ms_=10.0;     // a one-token step and one more verified row (measured, Arc 140T)
};
}

#pragma once
// The draft-length rule of Qwen4's MTP chain, granit's (basalt include/basalt/core/draft_cum.hpp): draft j stays
// while the chance that drafts 0..j are all accepted reaches a threshold. That chance is the product over i <= j of
// acceptance(p_i), where p_i is draft i's probability under the draft head and acceptance() is the rate at which
// drafts of that probability were accepted. A middling first draft is cheap to verify and often right, so it is
// proposed; a run of merely likely drafts stops once the joint chance decays. The chain makes draft j + 1 only
// after draft j stays, and the verify pass takes the drafts that stay. The GPU applies the rule (mtp_gate, see
// qwen4_ze_draft_gate.hpp); the host keeps the threshold. Only what is verified changes: the output stays
// one-token decoding's.
#include <array>
#include <cstdint>
#include <span>

namespace zero {
// granit's probability bins: [0, 0.3), [0.3, 0.5), [0.5, 0.7), [0.7, 0.8), [0.8, 0.9), [0.9, 0.95), [0.95, 0.99),
// [0.99, 1]; NaN has none (-1).
[[nodiscard]] int qwen4_draft_bin(float probability);
// The acceptance rate of a draft per bin, measured for this drafter as granit measured its own (its table is
// 0.12 0.26 0.43 0.51 0.59 0.66 0.79 0.96): 1632 drafts of the Q5_K MTP block with the screened head, four prompts,
// greedy and at temperature 0.7, adjacent bins that broke the order pooled. Ours run higher from 0.7 up, and
// granit's table cut drafts here that were accepted.
inline constexpr std::array<float,8> qwen4_draft_rates{0.14f,0.35f,0.43f,0.66f,0.66f,0.85f,0.85f,0.98f};
// The rate of a draft of that probability; 0 for NaN.
[[nodiscard]] float qwen4_draft_acceptance(float probability);
// Whether draft j stays: the products in the order mtp_gate takes them, in float.
[[nodiscard]] bool qwen4_draft_keep(std::span<const float> probability, uint32_t j, float threshold);

// mtp_gate's state: the host writes the rates once and `threshold` before a chain; the GPU resets `kept` and
// `stopped` at its first draft, then writes each draft's probability and counts the drafts that stay.
struct Qwen4DraftGate {
  uint32_t kept, stopped;
  float threshold;
  uint32_t unused;
  float probability[4];
  float rate[8];   // by qwen4_draft_bin
};

// granit's per-request threshold (DraftCumAdapt): it starts at 0.35 and falls toward 0.25 as the drafts are
// accepted more often than acceptance() predicts, since longer windows then pay. The observed and expected
// accepted counts decay per window.
class Qwen4DraftThreshold {
 public:
  static constexpr float base=0.35f, floor=0.25f;
  float value() const { return value_; }
  // A verified window: its drafts' probabilities and how many were accepted.
  void observe(std::span<const float> probability, uint32_t accepted);
  void reset() { *this=Qwen4DraftThreshold(); }

 private:
  double observed_=0, expected_=0;
  float value_=base;
};
}

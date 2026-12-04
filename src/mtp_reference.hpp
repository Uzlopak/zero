#pragma once
#include "mtp_model.hpp"

#include <functional>
#include <span>
#include <vector>

namespace zero {
// Standalone FP32 DSpark draft: DFlare-mixed target features as context K/V,
// an anchor plus mask block with bidirectional attention, and the recurrent
// (rnn_hidden) Markov head. It shares no code with the GPU drafter.
class MtpReference {
 public:
  [[nodiscard]] static Result<MtpReference> create(MtpWeights weights, uint32_t positions);
  // features holds rows x kMtpTaps x hidden values, taps in target-layer order,
  // for the consecutive target positions beginning at start.
  [[nodiscard]] Status ingest(std::span<const float> features, uint32_t start);
  // The anchor is the pending token at position `anchor_position`; every
  // earlier position must have been ingested. Returns block x hidden values.
  [[nodiscard]] Result<std::vector<float>> forward(std::span<const float> anchor_embedding,
                                                  uint32_t anchor_position);
  struct Step {
    std::vector<float> state, latent, logits;
    uint32_t token = 0;
    std::vector<float> head_input;
  };
  // The shared output head, including the caller's prescribed logit epilogue.
  using Head = std::function<std::vector<float>(std::span<const float>)>;
  // block - 1 greedy draft steps over the hidden states of the last forward.
  [[nodiscard]] Result<std::vector<Step>> rollout(std::span<const float> hidden, uint32_t anchor,
                                                  uint32_t anchor_position, const Head& head) const;
  const MtpConfig& config() const { return weights_.config; }

 private:
  explicit MtpReference(MtpWeights weights, uint32_t positions);
  std::vector<float> mix(const float* features, uint32_t row, const std::vector<float>& norm) const;
  // Per-head RMSNorm followed by the rotary embedding of one position.
  void norm_rope(float* head, const std::vector<float>& norm, uint32_t position) const;
  void attend(uint32_t layer, std::span<const float> q, uint32_t anchor_position,
              std::span<float> out) const;
  MtpWeights weights_;
  uint32_t positions_ = 0;
  std::vector<float> fuse_;  // softmax rows of fuse_weight
  // Per layer, positions x (kv_heads * head_dim).
  std::vector<std::vector<float>> keys_, values_;
  std::vector<float> f_rnn_;  // positions x hidden
  std::vector<bool> ingested_;
};

bool run_mtp_reference_tests();
}

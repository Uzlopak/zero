#pragma once
#include "reference/qwen35_config.hpp"
#include <span>
#include <string>
#include <vector>

namespace zero {
// One-sequence CPU model over the borrowed GGUF mapping, which must outlive it.
class Qwen35Reference {
 public:
  [[nodiscard]] static Result<Qwen35Reference> create(const GgufFile&);
  // Advances one position. Logits borrow the model until the next call; they are
  // empty when not requested. A failure leaves the sequence unusable.
  [[nodiscard]] Result<std::span<const float>> forward(uint32_t token, bool logits=true);
  // output_norm of the last position: the state the draft block continues from.
  std::span<const float> hidden() const { return hidden_; }
  // The draft block predicts the token after `token`, which sits at the next
  // draft position; state is the previous position's hidden row (zeros at 0).
  [[nodiscard]] Result<std::span<const float>> draft(uint32_t token, std::span<const float> state);
  std::span<const float> draft_hidden() const { return draft_hidden_; }
  // Drops draft positions from `position` on.
  [[nodiscard]] Status rewind_draft(uint32_t position);
  uint32_t draft_position() const { return draft_position_; }
  const Qwen35Config& config() const { return c_; }
 private:
  struct Layer { std::vector<float> history, state, keys, values; };
  Qwen35Reference(const GgufFile& file, Qwen35Config config);
  [[nodiscard]] Result<std::span<const uint8_t>> q8(const std::string& name, uint64_t k, uint64_t n) const;
  [[nodiscard]] Result<std::vector<float>> f32(const std::string& name, size_t count) const;
  [[nodiscard]] Result<std::vector<float>> mul(const std::string& name, std::span<const float> x, size_t n) const;
  [[nodiscard]] Result<std::vector<float>> norm(std::span<const float> x, const std::string& name) const;
  [[nodiscard]] Result<std::vector<float>> delta_net(const std::string& prefix, std::span<const float> x, Layer&) const;
  [[nodiscard]] Result<std::vector<float>> attention(const std::string& prefix, std::span<const float> x, Layer&,
      uint32_t position) const;
  [[nodiscard]] Result<std::vector<float>> embed(uint32_t token) const;
  [[nodiscard]] Result<std::vector<float>> feed_forward(const std::string& prefix, std::span<const float> x) const;
  const GgufFile* file_;
  Qwen35Config c_;
  std::unordered_map<std::string, const GgufTensor*> tensors_;
  std::vector<Layer> layers_;
  std::vector<float> logits_, hidden_, draft_hidden_, draft_logits_;
  Layer draft_layer_;
  uint32_t draft_position_=0;
  uint32_t position_=0;
  bool failed_=false;
};
}

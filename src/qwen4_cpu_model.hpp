#pragma once
// The CPU reference as a chat model: a temporary way to run Qwen4 until the GPU
// kernels exist. Token selection is on the CPU too.
#include "qwen4_reference.hpp"

#include <random>

namespace zero {
class Qwen4CpuModel {
 public:
  explicit Qwen4CpuModel(Qwen4Reference model) : model_(std::move(model)) {}
  size_t position() const { return position_; }
  void reset();
  [[nodiscard]] Status prefill(std::span<const uint32_t> tokens);
  [[nodiscard]] Status forward(uint32_t token);
  // The token selected from the last position's logits.
  [[nodiscard]] Result<int32_t> selected();
  [[nodiscard]] Status set_sampling(double temperature, double top_p, uint64_t seed);
 private:
  [[nodiscard]] Status step(uint32_t token, bool logits);
  Qwen4Reference model_;
  std::span<const float> logits_;
  std::mt19937_64 rng_;
  double temperature_=0, top_p_=1;
  size_t position_=0;
};
}

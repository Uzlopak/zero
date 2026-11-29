#pragma once

#include <cstdint>
#include <memory>
#include <span>

namespace zero {
class GgufFile;

// One autoregressive sequence. Returned logits borrow the runner until the
// next forward call. A prefill call can update state without evaluating logits.
class ModelRunner {
 public:
  ModelRunner(const GgufFile&, uint32_t max_positions);
  ~ModelRunner();
  std::span<const float> forward(uint32_t token, bool logits = true);
  // Updates the same state as forward, in prompt chunks of up to eight.
  // When requested, returns the logits for the last input token.
  std::span<const float> prefill(std::span<const uint32_t> tokens, bool logits = true);
  double mean_active_experts() const;
  double last_gpu_ms() const;
  uint32_t state_slots() const;
  uint32_t position() const;
 private:
  struct Impl;
  std::unique_ptr<Impl> impl_;
};

bool run_model_runner_tests();
}

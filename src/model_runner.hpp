#pragma once

#include <cstdint>
#include <cstddef>
#include <functional>
#include <memory>
#include <span>
#include <string>
#include <vector>

#include "specialization_ids.hpp"

namespace zero {
class GgufFile;
struct DispatchGraph;

struct ModelProfileEntry {
  std::string name;
  double gpu_ms{};
  uint64_t modeled_bytes{};
};

struct ModelProfile {
  std::vector<ModelProfileEntry> entries;
  double total_ms{};
};

bool profile_timestamps_sane(const ModelProfile&);

// One autoregressive sequence. Returned logits borrow the runner until the
// next forward call. A prefill call can update state without evaluating logits.
class ModelRunner {
 public:
  enum class Speculation { disabled, batched, scalar, ngram };
  enum class DraftRouting { top_two, full };
  ModelRunner(const GgufFile&, uint32_t max_positions, Speculation = Speculation::disabled,
              uint32_t verification_width = INKLING_PREFILL_BATCH, DraftRouting = DraftRouting::top_two,
              uint32_t greedy_vocab = 0, bool expert_prefill = false);
  ~ModelRunner();
  std::span<const float> forward(uint32_t token, bool logits = true);
  // Updates the same state as forward, in prompt chunks of up to eight.
  // When requested, returns the logits for the last input token.
  std::span<const float> prefill(std::span<const uint32_t> tokens, bool logits = true);
  // Speculation uses a separate one-pass draft cache. The target verifier
  // returns every active row, with logits_stride() elements per row.
  void warmup(uint32_t token);
  void draft_prefill(std::span<const uint32_t> tokens);
  std::span<const float> draft_forward(uint32_t token, bool logits = true);
  std::span<const float> verify(std::span<const uint32_t> tokens);
  void rewind(uint32_t position);
  void rewind_draft(uint32_t position);
  size_t logits_stride() const;
  uint32_t verification_width() const;
  uint32_t draft_top_k() const;
  // Returns the active selection rows when this vocabulary was recorded.
  std::span<const int32_t> greedy_tokens(size_t vocab) const;
  // Runs after submission and before the fence wait. The callback must not
  // access runner buffers or submit work to the queue.
  void on_submit(std::function<void()> callback);
  double mean_active_experts() const;
  double last_gpu_ms() const;
  void enable_profile(bool enabled = true);
  ModelProfile profile() const;
  void clear_profile();
  uint32_t state_slots() const;
  uint32_t position() const;
  const DispatchGraph& recorded_graph() const;
  std::string mermaid() const;
 private:
  struct Impl;
  std::unique_ptr<Impl> impl_;
};

bool run_model_runner_tests();
bool run_model_speculative_tests();
}

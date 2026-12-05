#pragma once
#include "status.hpp"

#include <cstdint>
#include <array>
#include <cstddef>
#include <functional>
#include <memory>
#include <optional>
#include <span>
#include <string>
#include <vector>

#include "specialization_ids.hpp"
#include "gpu_cache.hpp"
#include "model_moe_capture.hpp"
#include "model_head_capture.hpp"
#include "model_speculative.hpp"

namespace zero {
class GgufFile;
class MtpModel;
struct DispatchGraph;
struct AnalyticsOptions;

struct ModelProfileEntry {
  std::string name;
  double gpu_ms{};
  uint64_t modeled_bytes{};
  double start_ms{};    // from its submission's first timestamp
  uint32_t dispatch{};  // index into that submission's recorded graph
  std::optional<std::array<uint32_t,3>> runtime_grid{};
  std::vector<CacheCounterValue> cache_counters{};
};

struct ModelProfileSubmission {
  std::shared_ptr<const DispatchGraph> graph;
  size_t first_entry = 0, entry_count = 0;
  double gpu_ms = 0, timestamp_resolution_us = 0;
  uint32_t active_tokens = 0, context_begin = 0;
  bool need_logits = false, draft = false;
};
struct ModelProfile {
  std::vector<ModelProfileEntry> entries;
  double total_ms{};
  std::vector<ModelProfileSubmission> submissions{};
};

bool profile_timestamps_sane(const ModelProfile&);

// Expert use of one submission, summed over the logical layers.
struct ModelExpertUse {
  uint64_t unique = 0;       // distinct selected experts
  uint64_t shared = 0;       // of those, serving at least two active tokens
  uint64_t gate_direct = 0;  // rows a batched XMX graph sent to direct Gate/Up
};

// Draws each requested token on the GPU from the temperature-scaled nucleus.
// The seed fixes the sequence of draws, and reset() restarts it.
struct ModelSampling {
  double temperature, top_p;
  uint32_t seed;
};

// One autoregressive sequence. Returned logits borrow the runner until the
// next forward call. A prefill call can update state without evaluating logits.
// Invalid inputs leave cursors intact. A failed execution faults this runner:
// recreate it before inference/rewind because rolling GPU history may be changed.
class ModelRunner {
 public:
  // mtp retains the eight-row DSpark backbone and verifies on a four/eight-row target graph.
  enum class Speculation { disabled, batched, scalar, ngram, mtp };
  enum class DraftRouting { top_two, full };
  // Prefill capacities are multiples of 64 up to 1024. Explicit M512+ runs
  // can exceed the target Xe driver's default five-second job timeout.
  [[nodiscard]] static Result<ModelRunner> create(const GgufFile&, uint32_t max_positions, Speculation = Speculation::disabled,
              uint32_t verification_width = INKLING_PREFILL_BATCH, DraftRouting = DraftRouting::top_two,
              uint32_t greedy_vocab = 0, bool expert_prefill = false,
              std::optional<ModelSampling> = {}, const MtpModel* speculator = nullptr,
              uint32_t mtp_drafts = INKLING_PREFILL_BATCH - 1,
              uint32_t prefill_width = INKLING_DEFAULT_PREFILL_BATCH, bool cache_counters = false,
              std::optional<uint32_t> capture_moe_layer = {},bool capture_head = false);
  // Diagnostic copy of one logical layer from the last completed M1 submission.
  // Capture is opt-in at construction and excluded from performance acceptance.
  [[nodiscard]] Result<ModelMoeCapture> captured_moe() const;
  [[nodiscard]] Result<ModelHeadCapture> captured_head() const;
  // Owning copy of a one-based head step from the last successful MTP draft.
  // Reset or a failed draft attempt invalidates access; caller sets weight_identity.
  [[nodiscard]] Result<ModelHeadCapture> captured_mtp_head(uint32_t step) const;
  // Speculation::mtp only: tokens drafted behind the pending token, from the
  // context that the target submissions recorded. The span borrows the runner.
  [[nodiscard]] Result<std::span<const int32_t>> mtp_draft(uint32_t pending);
  bool mtp_adaptive() const;
  bool mtp_head_proxy() const;
  uint32_t mtp_short_drafts() const;
  // Adaptive 3->7 rollout, with p/q coupling when sampling is enabled.
  [[nodiscard]] Result<SpeculativeRound> mtp_round(uint32_t pending,uint32_t maximum,size_t vocab);
  // The draft's mapped output hidden states (block x hidden) after mtp_draft.
  std::span<const float> mtp_hidden() const;
  ~ModelRunner();
  ModelRunner(ModelRunner&&) noexcept;
  ModelRunner& operator=(ModelRunner&&) noexcept;
  [[nodiscard]] Result<std::span<const float>> forward(uint32_t token, bool logits = true);
  // Packed prefill uses the configured wide chunks and bounded tail graphs;
  // the legacy mode and speculative verification retain their own widths.
  // When requested, returns the logits for the last input token.
  [[nodiscard]] Result<std::span<const float>> prefill(std::span<const uint32_t> tokens, bool logits = true);
  using PrefillFallbackNotice = std::function<Status(uint32_t previous,uint32_t next)>;
  // Opt-in user-facing recovery. Strict checks and profiling retain the requested
  // batch. Recovery reloads weights and replays committed target/draft history.
  void allow_prefill_fallback(bool enabled = true,PrefillFallbackNotice notice = {});
  uint32_t prefill_batch() const;
  // Speculation uses a separate one-pass draft cache. The target verifier
  // returns every active row, with logits_stride() elements per row.
  [[nodiscard]] Status warmup(uint32_t token);
  [[nodiscard]] Status draft_prefill(std::span<const uint32_t> tokens);
  [[nodiscard]] Result<std::span<const float>> draft_forward(uint32_t token, bool logits = true);
  [[nodiscard]] Result<std::span<const float>> verify(std::span<const uint32_t> tokens);
  // For a runner created with sampling: changes the draws from the next
  // submission and restarts their sequence from the seed. A runner recorded
  // with top-p 1 keeps top-p 1.
  [[nodiscard]] Status set_sampling(const ModelSampling&);
  [[nodiscard]] Status rewind(uint32_t position);
  [[nodiscard]] Status rewind_draft(uint32_t position);
  // Starts a new sequence on the loaded weights: zeroes every retained KV and
  // ShortConv ring and clears all cursors. A faulted runner stays faulted.
  [[nodiscard]] Status reset();
  // Completes pending queue work. Forward/prefill already wait on their fence;
  // explicit boundaries also remain valid if submission becomes asynchronous.
  [[nodiscard]] Status synchronize();
  // True while every retained KV and ShortConv ring holds only zero bits.
  [[nodiscard]] Result<bool> state_clear() const;
  size_t logits_stride() const;
  size_t vocabulary_size() const;
  uint32_t verification_width() const;
  uint32_t last_batch_width() const;
  uint32_t draft_top_k() const;
  // Returns the active selection rows when this vocabulary was recorded: the
  // argmax tokens, or the drawn tokens when sampling.
  std::span<const int32_t> greedy_tokens(size_t vocab) const;
  // Runs after submission and before the fence wait. The callback must not
  // access runner buffers or submit work to the queue.
  void on_submit(std::function<Status()> callback);
  double mean_active_experts() const;
  [[nodiscard]] Result<double> last_gpu_ms() const;
  void enable_profile(bool enabled = true);
  uint32_t cache_counter_groups() const;
  [[nodiscard]] Status set_cache_counter_group(std::optional<uint32_t>);
  ModelProfile profile() const;
  void clear_profile();
  uint32_t state_slots() const;
  uint32_t position() const;
  [[nodiscard]] Result<const DispatchGraph*> recorded_graph() const;
  [[nodiscard]] Result<const DispatchGraph*> prefill_graph() const;
  [[nodiscard]] Result<const DispatchGraph*> verification_graph() const;
  // Zero before any submission. Tokens of one batch share an expert's weights.
  ModelExpertUse last_expert_use() const;
  [[nodiscard]] Result<std::string> mermaid(const AnalyticsOptions* options = nullptr) const;
  std::string device_description() const;
 private:
  struct Impl;
  explicit ModelRunner(std::unique_ptr<Impl>);
  [[nodiscard]] Status ready() const;
  std::unique_ptr<Impl> impl_;
  std::function<Result<std::unique_ptr<Impl>>(uint32_t)> recreate_;
  PrefillFallbackNotice fallback_notice_;
  bool fallback_enabled_ = false;
  std::optional<Error> recovery_error_;
};

bool run_model_runner_tests();
bool run_model_speculative_tests();
bool run_model_multi_turn_tests();
bool run_model_mtp_tests();
}

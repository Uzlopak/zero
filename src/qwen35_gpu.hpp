#pragma once
#include "gguf.hpp"
#include "model_runner.hpp"
#include "model_sampler.hpp"
#include "non_moe_gpu.hpp"
#include "qwen35_config.hpp"
#include "weight_repack.hpp"
#include <deque>
#include <functional>
#include <initializer_list>
#include <memory>
#include <optional>
#include <random>
#include <span>
#include <unordered_map>
#include <vector>

namespace zero {
struct Qwen35Options {
  uint32_t prefill_width=256;  // 1 disables the batched prompt graph
  bool xmx=true;              // matrix-unit prompt projections where supported
  // Prompt projections round their input to int8 per K32 block, as llama.cpp
  // does for Q8_0 weights. Clearing it keeps FP32 inputs. Devices without int8
  // matrix units take the FP32 path.
  bool int8=true;
  bool cache_counters=false;  // device supports Vulkan byte-counter replays
  // Tokens the draft block proposes per step; 0 disables drafting. Checking
  // are checked in exact FP32, whatever `int8` says.
  uint32_t draft=0;
  // As in llama.cpp: stop drafting before a proposal whose probability is below
  // draft_p_min (0: never), and drop drafts fewer than draft_min.
  float draft_p_min=0.f;
  uint32_t draft_min=0;
  // Draft proposals rank rows with a 2-bit copy of the output head and rescore
  // the close ones exactly. Devices without integer dot products use the head.
  bool screen=true;
  // Selects the token after the last row on the GPU; see selected(). `visible`
  // limits selection to the first token IDs (0: the whole vocabulary).
  bool select=false;
  uint32_t visible=0;
};

// One sequence on Vulkan. The GGUF mapping must outlive the runner.
class Qwen35Gpu {
 public:
  [[nodiscard]] static Result<std::unique_ptr<Qwen35Gpu>> create(const GgufFile&, uint32_t max_positions,
                                                                 Qwen35Options={});
  // Logits borrow mapped output until the next call. A failed execution faults
  // the runner because recurrent state may be partially updated.
  [[nodiscard]] Result<std::span<const float>> forward(uint32_t token);
  // Needs options.draft and a preceding prefill. `pending` is the selected token
  // for the current position. Returns the next tokens after it, selected with the
  // current sampling (at least one); the last is the new pending token. Drafts
  // are greedy; the check selects each position as a plain step would and stops
  // at the first that differs.
  [[nodiscard]] Result<std::vector<uint32_t>> speculate(uint32_t pending);
  // Diagnostic: draft logits for `token` at the next position, after a prefill.
  // Leaves that draft cache row holding this probe; reset() before reuse.
  [[nodiscard]] Result<std::span<const float>> probe_draft(uint32_t token);
  uint64_t drafted() const { return drafted_; }
  uint64_t accepted() const { return accepted_; }
  // Tokens the sequence holds.
  uint32_t position() const { return position_; }
  // Needs options.select. Temperature 0 is greedy; applies from the next call.
  [[nodiscard]] Status set_sampling(double temperature, double top_p, uint64_t seed);
  // The token the GPU selected after the last forward() or prefill().
  [[nodiscard]] Result<int32_t> selected() const;
  // Advances over all tokens in batches; returns the last token's logits.
  [[nodiscard]] Result<std::span<const float>> prefill(std::span<const uint32_t> tokens);
  const Qwen35Config& config() const { return c_; }
  std::string device_description() const;
  // Forgets the sequence; weights, graphs and profiles are kept.
  void reset();
  // While enabled, every submission is timestamped and appended to profile().
  void enable_profile(bool on) { profiling_=on; }
  const ModelProfile& profile() const { return profile_; }
  void clear_profile() { profile_={}; }
  uint32_t cache_counter_groups() const;
  [[nodiscard]] Status set_cache_counter_group(std::optional<uint32_t>);
  [[nodiscard]] Result<const DispatchGraph*> recorded_graph(bool batched=false) const;
 private:
  struct Matrix { const Buffer *payload, *scales; uint32_t k, n; };
  struct Projection { std::string name; Matrix w; const Buffer* y; };
  struct Graph {
    uint32_t width=0;
    std::unique_ptr<KernelBatch> owned;
    KernelBatch* batch=nullptr;  // `owned`, or the batch of an earlier stage
    const Buffer *step=nullptr, *stream=nullptr, *logits=nullptr;
    // Screen scores of a screened draft head.
    const Buffer *screen=nullptr;
    // Output-normed rows; `joined` is the draft block's input.
    const Buffer *hidden=nullptr, *joined=nullptr;
    bool deferred=false, exact=false, every_row=false;
    // Deferred stages publish accepted tokens with these, after the decision.
    std::vector<std::function<Status(KernelBatch&, const Buffer& step)>> commits;
    std::unordered_map<uint32_t,const Buffer*> packs;  // by input width
    const Buffer *ids=nullptr;  // embedding step: a header and the token IDs
    const Buffer *partials=nullptr, *draw=nullptr, *token=nullptr;
    std::optional<GpuSampler> sampler;
    // Prompt chunks: the output head and selection run only after the last chunk.
    std::optional<KernelGate> head_gate;
  };
  Qwen35Gpu(const GgufFile& file, Qwen35Config config, uint32_t positions, Qwen35Options);
  bool selects() const { return options_.select || options_.draft; }  // drafting steps need it near the context end
  [[nodiscard]] Status initialize();
  [[nodiscard]] Result<const GgufTensor*> tensor(const std::string&, GgufType, size_t values) const;
  [[nodiscard]] Result<const Buffer*> keep(Result<Buffer>);
  [[nodiscard]] Result<const Buffer*> zeros(size_t values);
  // Weights and sequence state are created once and shared by both graphs.
  [[nodiscard]] Result<const Buffer*> state(const std::string&, size_t values);
  [[nodiscard]] Result<const Buffer*> floats(const std::string&, size_t count);
  [[nodiscard]] Result<Matrix> matrix(const std::string&, uint32_t k, uint32_t n);
  // All projections read the same input and share one packed copy of it.
  // With `up`, the input is SiLU(x) * up, folded into the int8 pack (prompt graphs only).
  [[nodiscard]] Status dense(Graph&, const Buffer& x, std::initializer_list<Projection>, const Buffer* up=nullptr);
  [[nodiscard]] Status record(Graph&, uint32_t width);
  [[nodiscard]] Status record_embedding(Graph&);
  [[nodiscard]] Status record_selection(Graph&);
  [[nodiscard]] Status open(Graph&, uint32_t width, uint32_t capacity);
  [[nodiscard]] Status close(Graph&);
  // Appends the draft block over g.joined; the head also writes g.logits.
  [[nodiscard]] Status append_draft(Graph&, bool head);
  [[nodiscard]] Status append_argmax(Graph&, const Buffer& logits, uint32_t rows, const Buffer& partials,
                                     const Buffer& result);
  // Draft attention rows for the trunk tokens of this submission, whose
  // output-normed rows are `trunk.hidden`, then carries the last row.
  [[nodiscard]] Status append_follow(Graph& trunk);
  // Probe graph and the one-submission drafting step.
  [[nodiscard]] Status record_drafting();
  // Appends the probability of a draft and the decision to run the next step.
  [[nodiscard]] Status append_gate(Graph&, uint32_t draft, const Buffer& proposal, uint32_t mode);
  // Packs the screen once; the second appends a screened greedy proposal.
  [[nodiscard]] Status record_screen();
  [[nodiscard]] Status append_screened_argmax(Graph&, const Buffer& partials, const Buffer& result);
  [[nodiscard]] Status submit(Graph&, uint32_t active_tokens, uint32_t context_begin);
  [[nodiscard]] Status record_delta_net(Graph&, const std::string& prefix, const Buffer& x, const Buffer& mixed);
  [[nodiscard]] Status record_attention(Graph&, const std::string& prefix, const Buffer& x, const Buffer& mixed);
  [[nodiscard]] Status record_feed_forward(Graph&, const std::string& prefix, const Buffer& x, const Buffer& mixed);
  [[nodiscard]] Status record_norm(Graph&, const std::string& weight, const Buffer* delta, const Buffer& out,
                                   bool last_row=false);
  [[nodiscard]] Result<std::span<const float>> advance(Graph&, std::span<const uint32_t> tokens, bool last);
  [[nodiscard]] Status append_profile(KernelBatch&, uint32_t active_tokens, uint32_t context_begin);
  const GgufFile& file_;
  const Qwen35Config c_;
  const uint32_t positions_;
  Qwen35Options options_;  // initialize() clears what the device cannot do
  std::unordered_map<std::string,const GgufTensor*> tensors_;
  std::unique_ptr<VkDeviceContext> ctx_;
  std::unique_ptr<WeightRepack> repack_;
  std::deque<Buffer> buffers_;
  std::unordered_map<std::string,const Buffer*> shared_;
  std::unordered_map<std::string,Matrix> matrices_;
  Graph decode_, prompt_, probe_;
  // Drafting: proposals, check, decision, commit and redo in one batch.
  Graph verify_, redo_;
  std::vector<Graph> chain_;
  const Buffer *screen_codes_=nullptr, *screen_steps_=nullptr;
  // Draft stopping, recorded when draft_p_min is set: gates_[i] holds the
  // dispatch arguments of draft step i.
  std::deque<KernelGate> gates_;
  const Buffer *gate_state_=nullptr, *gate_partials_=nullptr;
  const Buffer *commit_step_=nullptr, *redo_step_=nullptr, *checked_=nullptr;
  const Buffer* check_draws_=nullptr;      // SampleParams per checked row
  std::vector<GpuSampler> check_samplers_;  // one per checked row
  uint64_t drafted_=0, accepted_=0;
  uint32_t position_=0;
  double temperature_=0, top_p_=1;
  std::mt19937_64 rng_;
  const Graph* selection_=nullptr;  // ran last and selected a token
  bool failed_=false;
  bool profiling_=false;
  ModelProfile profile_;
};
}

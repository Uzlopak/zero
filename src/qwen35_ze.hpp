#pragma once
#include "gguf.hpp"
#include "qwen35_config.hpp"
#include "model_sampler.hpp"
#include "ze_batch.hpp"
#include <deque>
#include <functional>
#include <initializer_list>
#include <memory>
#include <optional>
#include <random>
#include <span>
#include <string>
#include <unordered_map>
#include <vector>

namespace zero {
// Where the assembled kernels live: ZERO_KERNELS, else `ze` next to the executable.
std::string qwen35_ze_kernel_directory();
// "level-zero" and "vulkan" are explicit; "auto" takes Level Zero unless
// the kernels are missing.
bool qwen35_use_level_zero(const std::string& backend);

// Drafting: `length` proposals per step from the draft block, checked by the trunk in one submission.
struct Qwen35ZeDraft { uint32_t length=0, minimum=0; float p_min=0; bool screen=true; };  // screen: rank proposals with a 2-bit head

// One Qwen3.5 sequence on Level Zero, running the natively loaded kernels of shaders/ze.
// The GGUF mapping must outlive the runner.
class Qwen35Ze {
 public:
  // `kernels` is the directory holding the assembled <name>.bin files (build/ze).
  [[nodiscard]] static Result<std::unique_ptr<Qwen35Ze>> create(const GgufFile&, uint32_t max_positions,
      const std::string& kernels, uint32_t prefill_width=256, Qwen35ZeDraft draft={}, bool exact_prompt=false);
  // Advances over the tokens; the selected token and the logits of the last one are then available.
  [[nodiscard]] Status prefill(std::span<const uint32_t> tokens);
  [[nodiscard]] Status forward(uint32_t token);
  // Copies the last step's logits to the host; the span is valid until the next call.
  [[nodiscard]] Result<std::span<const float>> logits();
  // The token the GPU selected (greedy or sampled) after the last prefill() or forward().
  [[nodiscard]] Result<int32_t> selected() const;
  // After a prefill(): proposes tokens after `pending`, checks them and returns the accepted ones followed by the
  // check's own token; the sequence has advanced over `pending` and all but the last returned token.
  [[nodiscard]] Result<std::vector<uint32_t>> speculate(uint32_t pending);
  uint32_t drafted() const { return drafted_; }
  uint32_t accepted() const { return accepted_; }
  uint32_t position() const { return position_; }
  // Temperature 0 is greedy (the default); applies from the next call. Draws are seeded and reproducible.
  [[nodiscard]] Status set_sampling(double temperature, double top_p, uint64_t seed);
  const Qwen35Config& config() const { return c_; }
  std::string device_description() const;
  // Forgets the sequence; weights and graphs are kept.
  void reset();
  // While enabled, each submission's per-dispatch GPU times are summed by name into profile().
  void enable_profile(bool on) { profiling_=on; }
  const std::unordered_map<std::string,double>& profile() const { return profile_; }
  void clear_profile() { profile_.clear(); }

 private:
  struct Matrix { const ZeBuffer *payload, *scales; uint32_t k, n; };
  struct Projection { std::string name; Matrix w; const ZeBuffer* y; };
  struct Graph {
    uint32_t width=0;
    std::optional<ZeBatch> owned;
    ZeBatch* batch=nullptr;                               // `owned`, or the batch of the graph it follows
    // `state` holds the greedy token (word 0) and the sampler state; `token` the sampled one; `params` the draw.
    const ZeBuffer *step=nullptr, *stream=nullptr, *logits=nullptr, *ids=nullptr, *partials=nullptr, *state=nullptr,
        *params=nullptr, *token=nullptr, *sample_partials=nullptr, *hidden=nullptr, *joined=nullptr, *screen=nullptr;
    std::unordered_map<uint32_t,const ZeBuffer*> packs;  // int8 activation packs by input width
    std::optional<ZeGate> head_gate;                      // prompt chunks run the head after the last one
    std::optional<ZeGate> sample_gate;                    // the sampler runs only at temperature above zero
    // deferred: recurrences only record per-row deltas until a commit applies the accepted rows;
    // exact: FP32 projections; every_row: logits or hidden rows for every token (the draft check).
    bool deferred=false, exact=false, every_row=false;
    bool split=false;  // batched projections on the BF16-split matrix-engine path (dense_pack, dense_xmx, dense_fallback)
    std::vector<std::function<Status(ZeBatch&, const ZeBuffer& step)>> commits;
  };
  struct Kernels {
    ZeKernel swiglu, q8_pack, norm, conv, gdn, gdn_out, attn_prep, attn1, attn4, attn_merge, q8_xmx, dense, embedding, greedy, sample,
        dense_exact, dense_exact8, draft, draft_gate, conv_commit, gdn_commit, screen, screen_rescore, dense_pack, dense_xmx, dense_fallback;
  };
  Qwen35Ze(const GgufFile&, Qwen35Config, uint32_t positions, std::string kernels, Qwen35ZeDraft, bool exact_prompt);
  [[nodiscard]] Status initialize(uint32_t prefill_width);
  [[nodiscard]] Result<ZeKernel> load(const std::string& name);
  [[nodiscard]] Result<const GgufTensor*> tensor(const std::string&, GgufType, size_t values) const;
  // Zero-filled GPU-only buffer; `host` buffers are shared with the CPU (step, ids, logits, result).
  [[nodiscard]] Result<const ZeBuffer*> zeros(size_t values);
  [[nodiscard]] Result<const ZeBuffer*> host(size_t values);
  [[nodiscard]] Result<const ZeBuffer*> state(const std::string&, size_t values);
  [[nodiscard]] Result<const ZeBuffer*> floats(const std::string&, size_t count);
  [[nodiscard]] Result<Matrix> matrix(const std::string&, uint32_t k, uint32_t n);
  [[nodiscard]] Status open(Graph&, uint32_t width, uint32_t capacity=0);
  [[nodiscard]] Status record(Graph&);
  [[nodiscard]] Status dense(Graph&, const ZeBuffer& x, std::initializer_list<Projection>, const ZeBuffer* up=nullptr);
  [[nodiscard]] Status record_norm(Graph&, const std::string& weight, const ZeBuffer* delta, const ZeBuffer& out, bool last_row=false);
  [[nodiscard]] Status record_delta_net(Graph&, const std::string& prefix, const ZeBuffer& x, const ZeBuffer& mixed);
  [[nodiscard]] Status record_attention(Graph&, const std::string& prefix, const ZeBuffer& x, const ZeBuffer& mixed);
  [[nodiscard]] Status record_feed_forward(Graph&, const std::string& prefix, const ZeBuffer& x, const ZeBuffer& mixed);
  [[nodiscard]] Status record_head(Graph&, const ZeBuffer* delta);
  [[nodiscard]] Status advance(Graph&, std::span<const uint32_t> tokens, bool last);
  // Drafting (qwen35_ze_draft.cpp, qwen35_ze_check_rows.cpp).
  [[nodiscard]] Status append_draft(Graph&, bool head);
  [[nodiscard]] Status append_follow(Graph& trunk);
  [[nodiscard]] Status record_drafting();
  [[nodiscard]] Status record_check_rows();
  [[nodiscard]] Status record_screen();
  [[nodiscard]] Status append_screened_argmax(Graph&, const ZeBuffer& partials, const ZeBuffer& result);
  struct DraftArgs { const ZeBuffer *ids=nullptr, *joined=nullptr, *rows=nullptr, *result=nullptr, *commit=nullptr, *step=nullptr, *redo=nullptr; uint32_t extra=1, flags=0; };
  // One pass of the draft glue kernel (join 0, store 1, keep 2, decide 3); unused buffers are never read.
  [[nodiscard]] Status draft_pass(Graph&, const std::string& name, uint32_t mode, uint32_t groups, const DraftArgs&);
  [[nodiscard]] Status append_gate(Graph&, uint32_t draft, const ZeBuffer& proposal, uint32_t mode);

  const GgufFile& file_;
  const Qwen35Config c_;
  const uint32_t positions_;
  const std::string dir_;
  const Qwen35ZeDraft draft_;
  const bool exact_prompt_;  // prompt projections keep FP32 inputs (BF16 split on the matrix engine), as --exact on Vulkan
  std::unordered_map<std::string,const GgufTensor*> tensors_;
  std::unique_ptr<ZeContext> ctx_;
  std::deque<ZeModule> modules_;
  Kernels k_;
  std::deque<ZeBuffer> buffers_;
  std::unordered_map<std::string,const ZeBuffer*> shared_;
  std::unordered_map<std::string,Matrix> matrices_;
  Graph decode_, prompt_, verify_, redo_;
  std::vector<Graph> chain_;
  std::deque<ZeGate> gates_;
  std::vector<ZeGate*> greedy_gates_, sample_gates_;  // per checked row: argmax token (temperature 0) or sampler passes
  const ZeBuffer *carry_=nullptr, *commit_step_=nullptr, *redo_step_=nullptr, *checked_=nullptr, *draws_=nullptr,
      *gate_state_=nullptr, *gate_partials_=nullptr, *screen_codes_=nullptr, *screen_steps_=nullptr;
  uint32_t drafted_=0, accepted_=0;
  uint32_t position_=0;
  double temperature_=0, top_p_=1;
  std::mt19937_64 rng_;
  const Graph* ran_=nullptr;  // the graph of the last submission
  const ZeBuffer* staging_=nullptr;  // host copy of the logits for logits()
  bool sampled_=false;               // the last step drew its token (selected() reads `token`)
  bool failed_=false, profiling_=false;
  std::unordered_map<std::string,double> profile_;
};
}

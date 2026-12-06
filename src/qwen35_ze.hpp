#pragma once
#include "gguf.hpp"
#include "qwen35_config.hpp"
#include "model_sampler.hpp"
#include "ze_batch.hpp"
#include <deque>
#include <initializer_list>
#include <memory>
#include <optional>
#include <random>
#include <span>
#include <string>
#include <unordered_map>

namespace zero {
// One Qwen3.5 sequence on Level Zero, running the natively loaded kernels of shaders/ze
// (greedy selection, no drafting). The GGUF mapping must outlive the runner.
// Where the assembled kernels live: ZERO_KERNELS, else `ze` next to the executable.
std::string qwen35_ze_kernel_directory();
// "level-zero" and "vulkan" are explicit; "auto" takes Level Zero unless drafting or the exact prompt path (Vulkan only)
// is wanted or the kernels are missing.
bool qwen35_use_level_zero(const std::string& backend, bool draft, bool int8);

class Qwen35Ze {
 public:
  // `kernels` is the directory holding the assembled <name>.bin files (build/ze).
  [[nodiscard]] static Result<std::unique_ptr<Qwen35Ze>> create(const GgufFile&, uint32_t max_positions,
                                                                const std::string& kernels, uint32_t prefill_width=256);
  // Advances over the tokens; the selected token and the logits of the last one are then available.
  [[nodiscard]] Status prefill(std::span<const uint32_t> tokens);
  [[nodiscard]] Status forward(uint32_t token);
  // Copies the last step's logits to the host; the span is valid until the next call.
  [[nodiscard]] Result<std::span<const float>> logits();
  // The token the GPU selected (greedy or sampled) after the last prefill() or forward().
  [[nodiscard]] Result<int32_t> selected() const;
  uint32_t position() const { return position_; }
  // Temperature 0 is greedy (the default); applies from the next call. Draws are seeded and reproducible.
  [[nodiscard]] Status set_sampling(double temperature, double top_p, uint64_t seed);
  const Qwen35Config& config() const { return c_; }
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
    std::optional<ZeBatch> batch;
    // `state` holds the greedy token (word 0) and the sampler state; `token` the sampled one; `params` the draw.
    const ZeBuffer *step=nullptr, *stream=nullptr, *logits=nullptr, *ids=nullptr, *partials=nullptr, *state=nullptr,
        *params=nullptr, *token=nullptr, *sample_partials=nullptr;
    std::unordered_map<uint32_t,const ZeBuffer*> packs;  // int8 activation packs by input width
    std::optional<ZeGate> head_gate;                      // prompt chunks run the head after the last one
    std::optional<ZeGate> sample_gate;                    // the sampler runs only at temperature above zero
  };
  struct Kernels {
    ZeKernel swiglu, q8_pack, norm, conv, gdn, gdn_out, attn_prep, attn1, attn4, attn_merge, q8_xmx, dense, embedding, greedy, sample;
  };
  Qwen35Ze(const GgufFile&, Qwen35Config, uint32_t positions, std::string kernels);
  [[nodiscard]] Status initialize(uint32_t prefill_width);
  [[nodiscard]] Result<ZeKernel> load(const std::string& name);
  [[nodiscard]] Result<const GgufTensor*> tensor(const std::string&, GgufType, size_t values) const;
  // Zero-filled GPU-only buffer; `host` buffers are shared with the CPU (step, ids, logits, result).
  [[nodiscard]] Result<const ZeBuffer*> zeros(size_t values);
  [[nodiscard]] Result<const ZeBuffer*> host(size_t values);
  [[nodiscard]] Result<const ZeBuffer*> state(const std::string&, size_t values);
  [[nodiscard]] Result<const ZeBuffer*> floats(const std::string&, size_t count);
  [[nodiscard]] Result<Matrix> matrix(const std::string&, uint32_t k, uint32_t n);
  [[nodiscard]] Status open(Graph&, uint32_t width);
  [[nodiscard]] Status record(Graph&);
  [[nodiscard]] Status dense(Graph&, const ZeBuffer& x, std::initializer_list<Projection>, const ZeBuffer* up=nullptr);
  [[nodiscard]] Status record_norm(Graph&, const std::string& weight, const ZeBuffer* delta, const ZeBuffer& out, bool last_row=false);
  [[nodiscard]] Status record_delta_net(Graph&, const std::string& prefix, const ZeBuffer& x, const ZeBuffer& mixed);
  [[nodiscard]] Status record_attention(Graph&, const std::string& prefix, const ZeBuffer& x, const ZeBuffer& mixed);
  [[nodiscard]] Status record_feed_forward(Graph&, const std::string& prefix, const ZeBuffer& x, const ZeBuffer& mixed);
  [[nodiscard]] Status record_head(Graph&, const ZeBuffer* delta);
  [[nodiscard]] Status advance(Graph&, std::span<const uint32_t> tokens, bool last);

  const GgufFile& file_;
  const Qwen35Config c_;
  const uint32_t positions_;
  const std::string dir_;
  std::unordered_map<std::string,const GgufTensor*> tensors_;
  std::unique_ptr<ZeContext> ctx_;
  std::deque<ZeModule> modules_;
  Kernels k_;
  std::deque<ZeBuffer> buffers_;
  std::unordered_map<std::string,const ZeBuffer*> shared_;
  std::unordered_map<std::string,Matrix> matrices_;
  Graph decode_, prompt_;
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

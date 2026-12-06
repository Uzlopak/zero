#pragma once
#include "gguf.hpp"
#include "qwen35_config.hpp"
#include "ze_batch.hpp"
#include <deque>
#include <initializer_list>
#include <memory>
#include <optional>
#include <span>
#include <string>
#include <unordered_map>

namespace zero {
// One Qwen3.5 sequence on Level Zero, running the natively loaded kernels of shaders/ze
// (greedy selection, no drafting). The GGUF mapping must outlive the runner.
class Qwen35Ze {
 public:
  // `kernels` is the directory holding the assembled <name>.bin files (build/ze).
  [[nodiscard]] static Result<std::unique_ptr<Qwen35Ze>> create(const GgufFile&, uint32_t max_positions,
                                                                const std::string& kernels, uint32_t prefill_width=256);
  // Logits borrow mapped output until the next call; only the last chunk's logits are computed.
  [[nodiscard]] Result<std::span<const float>> prefill(std::span<const uint32_t> tokens);
  [[nodiscard]] Result<std::span<const float>> forward(uint32_t token);
  // The token the GPU selected (greedy) after the last prefill() or forward().
  [[nodiscard]] Result<int32_t> selected() const;
  uint32_t position() const { return position_; }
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
    const ZeBuffer *step=nullptr, *stream=nullptr, *logits=nullptr, *ids=nullptr, *partials=nullptr, *result=nullptr;
    std::unordered_map<uint32_t,const ZeBuffer*> packs;  // int8 activation packs by input width
    std::optional<ZeGate> head_gate;                      // prompt chunks run the head after the last one
  };
  struct Kernels {
    ZeKernel swiglu, q8_pack, norm, conv, gdn, gdn_out, attn_prep, attn1, attn4, attn_merge, q8_xmx, dense, embedding, greedy;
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
  [[nodiscard]] Result<std::span<const float>> advance(Graph&, std::span<const uint32_t> tokens, bool last);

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
  const Graph* ran_=nullptr;  // the graph of the last submission
  bool failed_=false, profiling_=false;
  std::unordered_map<std::string,double> profile_;
};
}

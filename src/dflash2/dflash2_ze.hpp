#pragma once
// The DFlash 2 drafter's block pass on Level Zero: the released geometry (hidden 2048, 5 sliding-window layers of
// 16 query / 2 KV heads of 128, MLP 6144, convolution group 16) with BF16 projections in device memory. Context taps
// go through `ingest` into per-layer K/V rings; `forward` runs one block of 8 rows against them. Every dispatch is an
// Xe kernel; the CPU reference in dflash2_reference.hpp is the oracle.
#include "dflash2/dflash2_model.hpp"
#include "qwen4/ze/qwen4_ze_kernel.hpp"
#include "ze/ze_batch.hpp"

#include <deque>
#include <optional>
#include <map>
#include <vector>

namespace zero {
class Dflash2Ze {
 public:
  static constexpr uint32_t ingest_rows=64;   // the most context rows one ingest call takes
  // `ring_rows`: positions the K/V rings keep, at least the window.
  [[nodiscard]] static Result<Dflash2Ze> create(ZeContext&, const std::string& directory, const Dflash2Weights&,
                                                uint32_t ring_rows);
  // `taps`: rows x targets x hidden floats on the device, for positions start .. start + rows - 1.
  [[nodiscard]] Status ingest(const ZeBuffer& taps, uint32_t rows, uint32_t start);
  // `embeddings`: block x hidden floats of the block's tokens at positions pos ..; the normed hidden rows land in
  // hidden().
  [[nodiscard]] Status forward(const ZeBuffer& embeddings, uint32_t pos);
  // The same with the embeddings already in input() (written by a kernel): block x hidden floats.
  const ZeBuffer& input() const { return *work_.at("x0"); }
  [[nodiscard]] Status run(uint32_t pos);
  // Device copies of host weights (BF16 keeps the top half of each float) and zeroed activations, owned here.
  [[nodiscard]] Result<const ZeBuffer*> keep(const std::vector<float>&, bool bf16);
  [[nodiscard]] Result<const ZeBuffer*> scratch(size_t floats);
  uint32_t ring_rows() const { return ring_rows_; }
  // With a sink, each submission runs timed and adds its dispatch times (and the gaps between) under prefix + dispatch name.
  void set_profile(std::map<std::string,double>* sink) { profile_=sink; }
  [[nodiscard]] static Status add_times(const ZeBatch&, const std::string& prefix, std::map<std::string,double>& sink);
  [[nodiscard]] Status run_timed(ZeBatch&, const std::string& prefix) const;
  // Kernels and buffers of a caller that builds its own dispatches next to the drafter (Dflash2ZeDraft).
  void adopt(const std::string& name, Qwen4ZeKernel kernel) { kernels_.emplace(name,std::move(kernel)); }
  const Qwen4ZeKernel& kernel(const std::string& name) const { return kernels_.at(name); }
  const ZeBuffer* own(ZeBuffer buffer) { buffers_.push_back(std::move(buffer)); return &buffers_.back(); }
  const ZeBuffer& hidden() const { return *output_; }
  [[nodiscard]] Status read_hidden(std::vector<float>& out) const;
  const Dflash2Config& config() const { return config_; }

 private:
  struct Layer {
    const ZeBuffer *q, *k, *v, *o, *gate, *up, *down, *attention_projection, *mlp_projection;       // BF16
    const ZeBuffer *input_norm, *post_norm, *q_norm, *k_norm, *attention_base, *mlp_base;          // FP32
    const ZeBuffer *ring_k, *ring_v;
  };
  Dflash2Ze(ZeContext& context, Dflash2Config config) : context_(context), config_(std::move(config)) {}
  [[nodiscard]] Status record_block(ZeBatch&);
  ZeContext& context_;
  Dflash2Config config_;
  std::map<std::string,Qwen4ZeKernel> kernels_;
  std::deque<ZeBuffer> buffers_;
  std::vector<Layer> layers_;
  const ZeBuffer *fc_=nullptr, *hidden_norm_=nullptr, *norm_=nullptr, *output_=nullptr;
  ZeBuffer block_step_, ingest_step_;               // {position, rows}: the run's first position and row count
  std::map<std::string,const ZeBuffer*> work_;      // activations by name
  uint32_t ring_rows_=0;
  std::map<std::string,double>* profile_=nullptr;
  std::optional<ZeBatch> block_;
  std::map<uint32_t,ZeBatch> ingests_;   // by row count, recorded once; they follow ingest_step_ and read ingest_taps_
  const ZeBuffer* ingest_taps_=nullptr;
  [[nodiscard]] Result<ZeBatch*> ingest_batch(uint32_t rows);
};
}

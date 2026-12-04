#pragma once

#include "gguf.hpp"
#include "non_moe_gpu.hpp"
#include "status.hpp"
#include "weight_repack.hpp"
#include <deque>

namespace zero {
struct ModelConfig {
  uint32_t hidden, blocks, loop_start, loop_end, passes, rank, block_span;
  uint32_t intermediate, experts, top, taps, window, relative, extent, log_floor;
  uint32_t vocab, context;
  // route_scale is the effective factor: metadata zero means identity (one).
  float epsilon, qk_clip, rel_clip, log_alpha, situ_beta, situ_linear_beta, route_scale, softcap;

  struct Attention {
    uint32_t heads, kv_heads, dim;
    bool sliding;
  };
  std::vector<Attention> attention;
  [[nodiscard]] static Result<ModelConfig> create(const GgufFile&);
  uint32_t state_slots() const;
 private:
  [[nodiscard]] Status initialize(const GgufFile&);
};

struct ModelMatrix {
  const Buffer* payload;
  const Buffer* scales;
  uint32_t k, n;
  GgufType type;
  // Only checked immutable Q8 source scales permit the INT8 head. Unknown
  // or nonfinite scales retain the reference's infinity/NaN arithmetic.
  bool q8_scales_finite=false;
  bool operator==(const ModelMatrix&) const = default;
};
inline bool dense_host_readable(std::string_view name) {
  return name.ends_with(".attn_gate.weight") || name.ends_with(".attn_sink_proj.weight") ||
      name.ends_with(".attn_rel.weight");
}
[[nodiscard]] Result<std::optional<Buffer>> pack_exact_bf16(VkDeviceContext&, std::span<const float>);
[[nodiscard]] Result<std::vector<VkDeviceSize>> model_weight_buffer_sizes(
    VkDeviceContext&,const GgufFile&,const ModelConfig&);

class ModelWeights {
 public:
  [[nodiscard]] static Result<ModelWeights> create(VkDeviceContext&, const GgufFile&);
  [[nodiscard]] Result<const GgufTensor*> tensor(const std::string&) const;
  bool has(const std::string&) const;
  [[nodiscard]] Result<std::span<const uint8_t>> raw(const std::string&, GgufType, std::initializer_list<uint64_t>) const;
  [[nodiscard]] Result<std::span<const float>> f32(const std::string&, std::initializer_list<uint64_t>) const;
  [[nodiscard]] Result<ModelMatrix> matrix(const std::string&, uint32_t k, uint32_t n);
  [[nodiscard]] Result<ModelMatrix> loop_down(const std::string&, uint32_t k, uint32_t n);
  [[nodiscard]] Result<ModelMatrix> qkv(const std::string& prefix, uint32_t k, uint32_t q, uint32_t kv);
  // Retire one-shot uploads and release staging after graph construction.
  // Cached matrices remain valid; a later Q8 upload recreates its engine.
  [[nodiscard]] Status finish_preparation();
  WeightRepack* repacker() const { return repack_.get(); }
 private:
  ModelWeights(VkDeviceContext& ctx, const GgufFile& file) : ctx_(ctx), file_(file) {}
  [[nodiscard]] Result<ModelMatrix> upload_q8(std::span<const std::span<const uint8_t>>, uint32_t k, uint32_t n,
                                           bool cpu_readable=false);
  [[nodiscard]] Status prepare_dense();
  bool batching_dense_=false;
  VkDeviceContext& ctx_;
  const GgufFile& file_;
  std::unordered_map<std::string, const GgufTensor*> tensors_;
  std::unordered_map<std::string, ModelMatrix> loaded_;
  std::unordered_map<std::string, ModelMatrix> loop_down_;
  std::deque<Buffer> buffers_;
  std::unique_ptr<WeightRepack> repack_;
};
}

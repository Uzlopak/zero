#pragma once

#include "model_weights.hpp"
#include "model_moe.hpp"
#include "specialization_ids.hpp"
#include "kv_cache.hpp"

#include <mutex>

namespace zero {
struct ModelState {
  KvCache cache;
  Buffer position;
  std::array<Buffer, 4> convolution;
  std::array<GpuClearRange,6> clear_ranges() const;
  [[nodiscard]] static Result<ModelState> create(VkDeviceContext&, const ModelConfig&, uint32_t physical, uint32_t positions,
      uint32_t maximum_batch=INKLING_EXPERT_PREFILL_BATCH,bool defer_initialization=false);
};

struct ModelDepthPair {
  const Buffer* attention;
  const Buffer* messages;
};
struct ModelHeadResult {
  const Buffer* logits;
  const Buffer* partials;
  uint32_t partial_count;
};
struct ModelLoopProjection {
  const Buffer* messages;
  ModelMatrix down;
  const Buffer* rank;
};

// One model owns its immutable source matrices for the cache lifetime.
class ModelAttentionWeightCache {
 public:
  explicit ModelAttentionWeightCache(const VkDeviceContext& ctx) : device_(ctx.device()) {}
 private:
  friend class ModelGpu;
  struct Pack {
    const Buffer *payload=nullptr, *scales=nullptr;
    std::array<uint32_t,3> payload_offset{}, scale_offset{};
  };
  VkDevice device_;
  std::mutex mutex_;
  std::deque<Buffer> storage_;
  std::vector<std::pair<std::array<ModelMatrix,3>,Pack>> entries_;
};

enum class DecodeProjectionWeights { snapshot, reuse_immutable, compact };

class ModelGpu {
 public:
  [[nodiscard]] static Result<ModelGpu> create(VkDeviceContext&, KernelBatch&, const ModelConfig&, const Buffer& step, uint32_t batch,
           bool staged_projections = false, bool deferred_activations = false, bool int8_head_default = false);
  // Host-initialized static packs are bound immediately and excluded from
  // transient aliasing. GPU-produced activations can defer backing allocation.
  [[nodiscard]] Result<const Buffer*> allocate(size_t values, bool host_initialized = false);
  [[nodiscard]] Status materialize();
  // Every activation buffer allocated so far except `keep`: their contents
  // live only within one submission.
  std::vector<Buffer*> transient(std::span<const Buffer* const> keep) const;
  [[nodiscard]] Result<const Buffer*> dense(std::string, const Buffer&, ModelMatrix, uint32_t m = 0, bool lm_head = false);
  [[nodiscard]] Result<ModelHeadResult> lm_head(const Buffer&, ModelMatrix, uint32_t rows,
      uint32_t visible_vocab = 0,std::string_view name = {});
  // Q/K/V can have distinct normalized inputs; auxiliary projections use Q.
  [[nodiscard]] Result<std::array<const Buffer*,6>> attention_projections(std::array<const Buffer*,3> input,
      ModelMatrix qkv, ModelMatrix gate, ModelMatrix sink, ModelMatrix relative,
      uint32_t q_rows, uint32_t kv_rows, DecodeProjectionWeights weights = DecodeProjectionWeights::snapshot,
      ModelAttentionWeightCache* cache = nullptr);
  [[nodiscard]] Result<std::array<const Buffer*,8>> full_attention_projections(std::array<const Buffer*,3> input,
      ModelMatrix qkv, ModelMatrix gate, ModelMatrix sink, ModelMatrix relative, uint32_t q_rows,
      uint32_t kv_rows, ModelMatrix key_taps, ModelMatrix value_taps, ModelAttentionWeightCache* cache = nullptr);
  [[nodiscard]] Result<std::array<const Buffer*,3>> qkv(std::array<const Buffer*, 3>, ModelMatrix,
                                   uint32_t q, uint32_t kv);
  [[nodiscard]] Result<const Buffer*> embed(const Buffer& step, const Buffer& greedy, ModelMatrix);
  [[nodiscard]] Result<const Buffer*> embed_norm(const Buffer& step, const Buffer& greedy, ModelMatrix, ModelMatrix norm);
  [[nodiscard]] Result<const Buffer*> norm(const Buffer&, uint32_t rows, uint32_t width, const ModelMatrix* weight,
                     std::string name = "rms");
  [[nodiscard]] Result<const Buffer*> clip(const Buffer&, uint32_t rows, uint32_t width, float threshold,
                     bool scale_position, const ModelMatrix* weight);
  [[nodiscard]] Result<const Buffer*> elementwise(const Buffer&, const Buffer&, bool gate);
  [[nodiscard]] Result<const Buffer*> softcap(const Buffer&, uint32_t width, uint32_t rows = 1);
  [[nodiscard]] Result<const Buffer*> select_row(const Buffer&, uint32_t width, uint32_t row);
  [[nodiscard]] Result<const Buffer*> mix(std::span<const Buffer* const> earlier, const Buffer& current, ModelMatrix queries,
                   const ModelMatrix* norm = nullptr, uint32_t selected_query = UINT32_MAX);
  // One launch for an unweighted attention mix and a four-query message mix.
  [[nodiscard]] Result<ModelDepthPair> mix_pair(std::span<const Buffer* const> attention_earlier,
      const Buffer& attention_current, ModelMatrix attention_queries,
      std::span<const Buffer* const> message_earlier, const Buffer& message_current,
      ModelMatrix message_queries, uint32_t attention_selected = UINT32_MAX);
  [[nodiscard]] Result<const Buffer*> control(const Buffer&, const Buffer& messages, uint32_t branch,
                         ModelMatrix down, ModelMatrix gain, ModelMatrix forget);
  [[nodiscard]] Result<const Buffer*> control_norm(const Buffer&, const Buffer& messages, uint32_t branch,
                            ModelMatrix down, ModelMatrix gain, ModelMatrix forget, ModelMatrix norm,
                            const Buffer* supplied_rank = nullptr);
  [[nodiscard]] Result<std::array<const Buffer*,3>> control_qkv_norm(std::array<const Buffer*,3> input,
                            const Buffer& messages, std::array<ModelMatrix,3> down,
                            std::array<ModelMatrix,3> gain, std::array<ModelMatrix,3> forget,
                            std::array<ModelMatrix,3> norm,
                            std::array<const Buffer*,3> supplied_rank = {});
  [[nodiscard]] Result<std::array<const Buffer*,3>> control_qkv_mix_norm(std::span<const Buffer* const> earlier,
      const Buffer& current, ModelMatrix queries, const Buffer& messages,
      std::array<ModelMatrix,3> down, std::array<ModelMatrix,3> gain,
      std::array<ModelMatrix,3> forget, std::array<ModelMatrix,3> norm);
  [[nodiscard]] Result<std::array<const Buffer*,2>> attention_boundary(std::span<const Buffer* const> earlier,
                            const Buffer& input, const Buffer& projected, ModelMatrix taps,
                            Buffer& state, ModelMatrix queries, const ModelMatrix* norm,
                            bool add_residual, const ModelMoeRouting* routing = nullptr,
                            const ModelLoopProjection* loop = nullptr);
  [[nodiscard]] Result<std::array<const Buffer*,4>> qkv_post(const Buffer& q, const Buffer& k, const Buffer& v,
                                     const Buffer& relative, ModelMatrix k_taps, ModelMatrix v_taps,
                                     ModelMatrix q_clip, ModelMatrix relative_clip, ModelState&,
                                     uint32_t physical, const Buffer* k_dynamic, const Buffer* v_dynamic,
                                     bool consume_projections=false);
  [[nodiscard]] Result<const Buffer*> convolve(const Buffer&, const Buffer&, Buffer& state,
                          uint32_t channels, uint32_t heads = 0, const Buffer* dynamic = nullptr);
  [[nodiscard]] Result<const Buffer*> attention(const Buffer& q, const Buffer& k, const Buffer& v,
                           const Buffer& relative, const Buffer& bias, const Buffer& sink,
                           ModelState&, uint32_t physical, const Buffer* gate = nullptr);
  [[nodiscard]] Result<const Buffer*> last_row(const Buffer&);
 private:
  ModelGpu(VkDeviceContext&, KernelBatch&, const ModelConfig&, const Buffer&, uint32_t, bool, bool, bool);
  [[nodiscard]] Result<std::array<const Buffer*,2>> boundary_route(std::span<const Buffer* const> earlier,
      const Buffer& input, const Buffer& projected, ModelMatrix taps, Buffer& state,
      ModelMatrix queries, const ModelMatrix* norm, bool add_residual, const ModelMoeRouting&);
  [[nodiscard]] Result<std::array<const Buffer*,2>> boundary_loop(std::span<const Buffer* const> earlier,
      const Buffer& input, const Buffer& projected, ModelMatrix taps, Buffer& state,
      ModelMatrix queries, bool add_residual, const ModelLoopProjection&);
  [[nodiscard]] Result<const Buffer*> attention_decode(const Buffer& q, const Buffer& k, const Buffer& v,
      const Buffer& relative, const Buffer& bias, const Buffer& sink,
      ModelState&, uint32_t physical, const Buffer* gate);
  [[nodiscard]] Result<const Buffer*> op(std::string, uint32_t mode, const Buffer&, uint32_t width,
                   const Buffer* operand, uint32_t aux = 1);
  [[nodiscard]] Result<Buffer*> parameters(float epsilon, float threshold = 0.0f, float cap = 0.0f);
  std::unique_ptr<ModelAttentionWeightCache> local_attention_weights_;
  [[nodiscard]] Result<ModelAttentionWeightCache::Pack> attention_auxiliary_pack(
      const std::array<ModelMatrix,3>&, bool reuse, ModelAttentionWeightCache*);
  [[nodiscard]] Result<std::array<const Buffer*,6>> sliding_decode_projections(
      std::array<const Buffer*,3>, ModelMatrix qkv, ModelMatrix gate, ModelMatrix sink,
      ModelMatrix relative, uint32_t q, uint32_t kv);
  [[nodiscard]] static Status validate_attention_matrix(ModelMatrix, uint32_t width);
  [[nodiscard]] Status record_loop_down(const Buffer& input, const Buffer& messages, uint32_t branch,
      ModelMatrix down, const Buffer& rank, bool group_f32);
  struct LoopGateBranch {
    const Buffer *rank, *input, *output;
    ModelMatrix gain, forget, norm;
  };
  [[nodiscard]] Result<bool> record_compact_gate(std::span<const LoopGateBranch>,
      const Buffer& messages, uint32_t slot);
  bool can_stage_q8(uint32_t k, uint32_t n) const;
  [[nodiscard]] Result<ModelHeadResult> lm_head_reference(const Buffer&,ModelMatrix,uint32_t,
      uint32_t,std::string_view,const Buffer& step);
  [[nodiscard]] Result<ModelHeadResult> int8_batch_head(const Buffer&,ModelMatrix,uint32_t,uint32_t);
  [[nodiscard]] Status staged_q8(std::string, const Buffer&, ModelMatrix, const Buffer&,
                 uint32_t width, uint32_t weight_offset = 0);
  [[nodiscard]] Status dense_xmx(std::string, const Buffer&, ModelMatrix, const Buffer&);
  VkDeviceContext& ctx_;
  KernelBatch& batch_;
  const ModelConfig& c_;
  std::deque<Buffer> storage_;
  std::vector<Buffer*> activations_;
  const Buffer& step_;
  const uint32_t m_;
  const bool staged_projections_;
  const bool deferred_activations_;
  const bool int8_head_default_;
  const Buffer* norm_parameters_ = nullptr;
  const Buffer* mix_parameters_ = nullptr;
};
}

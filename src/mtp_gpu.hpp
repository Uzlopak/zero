#pragma once
#include "model_gpu.hpp"
#include "mtp_kernels.hpp"
#include "mtp_model.hpp"

#include <array>
#include <memory>
#include <span>
#include <vector>

namespace zero {
struct Q2HeadProxy;
// Draft weights retain hidden_out in FP32. The shared target head is applied
// after its correction is added to the draft hidden vector; no FP16 head fold.
struct MtpGpuWeights {
  struct Layer {
    Buffer qkv, context, output, gate_up, down;
    // Each norm buffer holds the weights followed by the RMS epsilon.
    Buffer dflare_norm, input_norm, post_norm, q_norm, k_norm, k_norm_context;
  };
  std::vector<Layer> layers;
  std::vector<Buffer> alpha;  // softmax rows of fuse_weight: layers, then the Markov head
  Buffer mask, final_norm, markov_norm;
  Buffer recurrent_context, recurrent_sparse, recurrent_bias, embedding, head_bias;
  Buffer hidden_out;  // FP32 [hidden][rank], widened exactly from checkpoint BF16
  Buffer rope;    // [position][cos | sin]
  [[nodiscard]] static Result<std::unique_ptr<MtpGpuWeights>> create(VkDeviceContext&,
      const MtpModel&, const ModelConfig&, ModelMatrix head, uint32_t rope_positions);
};

// Drafts up to block - 1 tokens behind a pending anchor token. The target
// graphs feed it their tapped features through record_context().
class MtpDrafter {
 public:
  // vocab bounds the greedy draft; positions is the target context length. The
  // Markov rollout stops after `drafts` tokens (at most block - 1).
  [[nodiscard]] static Result<std::unique_ptr<MtpDrafter>> create(VkDeviceContext&, const MtpModel&,
      const ModelConfig&, ModelMatrix embedding, ModelMatrix embedding_norm, ModelMatrix head,
      uint32_t positions, uint32_t vocab, uint32_t drafts, bool staged = false,
      const Q2HeadProxy* proxy = nullptr,uint32_t short_drafts = 3);
  // Appends the context update to a target graph. taps are width x hidden FP32
  // features in target_layers order; step begins with past and count, and rows
  // below count enter the draft cache at positions past..past + count - 1.
  [[nodiscard]] Status record_context(KernelBatch&, std::span<const Buffer* const> taps,
                                     const Buffer& step, uint32_t width);
  // past counts the committed target positions, all of them already recorded;
  // f_row is the row of position past - 1 in the latest context update.
  // profile timestamps every dispatch; batch().profile() then reports them.
  [[nodiscard]] Result<std::span<const int32_t>> draft(uint32_t anchor, uint32_t past, uint32_t f_row,
                                                      bool profile = false);
  using Pick = std::function<Result<int32_t>(uint32_t,std::span<const float>)>;
  using Extend = std::function<bool()>;
  [[nodiscard]] Result<std::span<const int32_t>> staged_draft(uint32_t anchor,uint32_t past,
      uint32_t f_row,uint32_t maximum,const Pick&,const Extend&);
  bool staged() const { return staged_; }
  bool head_proxy() const { return proxy_payload_.handle()!=VK_NULL_HANDLE; }
  uint32_t short_drafts() const { return short_drafts_; }
  [[nodiscard]] Result<double> step_confidence(uint32_t step) const;
  [[nodiscard]] Result<int32_t> step_token(uint32_t step) const;
  double head_ms() const { return head_ms_; }
  // Zeroes the draft cache. No submission may be in flight.
  void reset();
  bool state_clear() const;
  const MtpConfig& config() const { return config_; }
  const KernelBatch& batch() const { return batch_; }
  // Mapped results of the last draft, for parity tests.
  const Buffer& hidden() const { return *hidden_; }
  const Buffer& state(uint32_t step) const { return *states_[step]; }
  const Buffer& latent(uint32_t step) const { return *latents_[step]; }
  [[nodiscard]] Result<const Buffer*> step_logits(uint32_t step) const;
  [[nodiscard]] Result<const Buffer*> step_head_input(uint32_t step) const;

 private:
  MtpDrafter(VkDeviceContext&, MtpConfig, KernelBatch, uint32_t positions, uint32_t vocab,
             uint32_t drafts);
  [[nodiscard]] Status allocate_state();
  [[nodiscard]] Status record_draft(const ModelConfig&, ModelMatrix embedding,
                                   ModelMatrix embedding_norm, ModelMatrix head);
  [[nodiscard]] Status record_layer(uint32_t layer);
  [[nodiscard]] Status record_markov(ModelMatrix head,const ModelConfig&,const Buffer& head_step);
  [[nodiscard]] Result<ModelHeadResult> record_proxy_head(KernelBatch&,const Buffer&,ModelMatrix,float cap);
  [[nodiscard]] Result<const Buffer*> make(size_t bytes);
  MtpCache cache(uint32_t layer) const;
  VkDeviceContext& ctx_;
  MtpConfig config_;
  KernelBatch batch_;
  uint32_t positions_, vocab_, drafts_;
  std::unique_ptr<MtpGpuWeights> weights_;
  std::optional<ModelGpu> gpu_;
  std::optional<ModelGpu> head_gpu_;
  bool staged_ = false;
  uint32_t short_drafts_=3;
  Buffer proxy_payload_,proxy_scales_;
  double head_ms_=0;
  const Buffer* confidences_=nullptr;
  std::vector<std::unique_ptr<KernelBatch>> head_batches_;
  std::vector<ModelGpu> staged_heads_;
  std::deque<Buffer> storage_;
  struct Cache {
    Buffer keys, values;
    uint32_t capacity;
  };
  std::vector<Cache> caches_;
  Buffer markov_context_;  // split BF16 [target rows][2 * hidden]
  Buffer params_, step_, draft_tokens_, bank_;
  // Draft graph intermediates.
  const Buffer *residual_ = nullptr, *input_ = nullptr, *qkv_ = nullptr, *queries_ = nullptr,
      *attended_ = nullptr, *attended_split_ = nullptr, *projected_ = nullptr, *inner_ = nullptr, *expanded_ = nullptr,
      *activated_ = nullptr, *concat_ = nullptr, *hidden_ = nullptr, *head_input_ = nullptr,
      *context_ = nullptr;
  std::vector<const Buffer*> step_logits_,head_inputs_;
  std::vector<const Buffer*> states_, latents_;
};

bool run_mtp_gpu_tests();
}

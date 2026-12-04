#include "mtp_gpu.hpp"
#include "mtp_direct_head.hpp"

namespace zero {
// The draft graph: [anchor, mask x 7] through the draft layers,
// then one recurrent Markov step and one shared output-head projection per
// requested draft token. Each layer's attention reads
// the cache that holds the committed context followed by this block.
Status MtpDrafter::record_draft(const ModelConfig& target, ModelMatrix embedding,
                                ModelMatrix embedding_norm, ModelMatrix head) {
  const auto& c = config_;
  const uint32_t block = c.block, h = c.hidden;
  const size_t rows = block, i = c.intermediate, q = size_t(c.q_heads) * c.head_dim,
               kv = size_t(c.kv_heads) * c.head_dim;
  // Two BF16 planes take as many bytes as FP32 values.
  const auto allocate = [&](const Buffer*& destination, size_t values) -> Status {
    ZERO_ASSIGN(buffer, make(values * sizeof(float)));
    destination = buffer;
    return {};
  };
  ZERO_CHECK(allocate(residual_, rows * h));
  ZERO_CHECK(allocate(input_, rows * h));
  ZERO_CHECK(allocate(qkv_, rows * (q + 2 * kv)));
  ZERO_CHECK(allocate(queries_, rows * q));
  ZERO_CHECK(allocate(attended_, rows * q));
  ZERO_CHECK(allocate(attended_split_, rows * q));
  ZERO_CHECK(allocate(projected_, rows * h));
  ZERO_CHECK(allocate(inner_, rows * h));
  ZERO_CHECK(allocate(expanded_, rows * 2 * i));
  ZERO_CHECK(allocate(activated_, rows * i));
  ZERO_CHECK(allocate(concat_, rows * 2 * h));
  ZERO_CHECK(allocate(hidden_, rows * h));
  ZERO_CHECK(allocate(head_input_, rows * h));
  ZERO_CHECK(allocate(context_, rows * 3 * c.rank));
  ZERO_ASSIGN(gpu, ModelGpu::create(ctx_, batch_, target, step_, block, true));
  gpu_.emplace(std::move(gpu));
  ZERO_CHECK(batch_.set_scope({"MTP block input"}));
  ZERO_ASSIGN(anchor, gpu_->embed_norm(step_, bank_, embedding, embedding_norm));
  ZERO_CHECK(mtp_block_input(batch_, *anchor, weights_->mask, weights_->layers[0].input_norm,
                             *residual_, *input_, block, h));
  for (uint32_t l = 0; l < c.layers; ++l) ZERO_CHECK(record_layer(l));
  ZERO_ASSIGN(head_step,make(4*sizeof(uint32_t)));
  head_step->data<uint32_t>()[1]=1;
  ZERO_ASSIGN(head_gpu,ModelGpu::create(ctx_,batch_,target,*head_step,1));
  head_gpu_.emplace(std::move(head_gpu));
  ZERO_CHECK(mtp_dense(batch_, *concat_, weights_->recurrent_context, *context_, block, 2 * h,
                       3 * c.rank));
  ZERO_CHECK(record_markov(head,target,*head_step));
  return batch_.prepare(0, true);
}

Status MtpDrafter::record_layer(uint32_t l) {
  const auto& c = config_;
  const uint32_t block = c.block, h = c.hidden, i = c.intermediate;
  const uint32_t q = c.q_heads * c.head_dim, kv = c.kv_heads * c.head_dim;
  const MtpHeads heads{c.q_heads, c.kv_heads, c.head_dim};
  const auto& w = weights_->layers[l];
  ZERO_CHECK(batch_.set_scope({"MTP layer " + std::to_string(l)}));
  ZERO_CHECK(mtp_dense(batch_, *input_, w.qkv, *qkv_, block, h, q + 2 * kv));
  ZERO_CHECK(mtp_block_qk(batch_, heads, *qkv_, w.q_norm, w.k_norm, weights_->rope, *queries_,
                          cache(l), params_, block));
  // A context no longer than the window never wraps and reads every position.
  const uint32_t window = c.is_local(l) && positions_ > c.window ? c.window : 0u;
  ZERO_CHECK(mtp_attention(batch_, heads, *queries_, cache(l), *attended_, params_, block, window));
  ZERO_CHECK(mtp_split(batch_, *attended_, *attended_split_, block, q));
  ZERO_CHECK(mtp_dense(batch_, *attended_split_, w.output, *projected_, block, q, h));
  ZERO_CHECK(mtp_add_norm(batch_, *projected_, w.post_norm, *residual_, *inner_, block, h));
  ZERO_CHECK(mtp_dense(batch_, *inner_, w.gate_up, *expanded_, block, h, 2 * i));
  ZERO_CHECK(mtp_swiglu(batch_, *expanded_, *activated_, block, i));
  ZERO_CHECK(mtp_dense(batch_, *activated_, w.down, *projected_, block, i, h));
  if (l + 1 < c.layers)
    return mtp_add_norm(batch_, *projected_, weights_->layers[l + 1].input_norm, *residual_, *input_,
                        block, h);
  return mtp_final_norm(batch_, {*projected_, weights_->head_bias, weights_->final_norm, *residual_,
      markov_context_, params_, *concat_, *hidden_, *head_input_}, block, h);
}

Status MtpDrafter::record_markov(ModelMatrix head,const ModelConfig& target,const Buffer& head_step) {
  const auto& c = config_;
  ZERO_CHECK(batch_.set_scope({"MTP Markov head"}));
  step_logits_.assign(c.block,nullptr);
  head_inputs_.assign(c.block,nullptr);
  states_.assign(c.block, nullptr);
  latents_.assign(c.block, nullptr);
  for (uint32_t step = 0; step < c.block; ++step) {
    ZERO_ASSIGN(state, make(size_t(c.rank) * sizeof(float)));
    ZERO_ASSIGN(latent, make(size_t(c.rank) * sizeof(float)));
    states_[step] = state;
    latents_[step] = latent;
  }
  const ModelMatrix hidden_out{&weights_->hidden_out,&weights_->hidden_out,c.rank,c.hidden,GgufType::F32};
  if (staged_) { ZERO_ASSIGN(values,make(c.block*sizeof(float))); confidences_=values; }
  staged_heads_.reserve(drafts_);
  for (uint32_t step = 1; step <= drafts_; ++step) {
    KernelBatch* selected=&batch_;
    ModelGpu* head_builder=&*head_gpu_;
    if (staged_) {
      ZERO_ASSIGN(value,KernelBatch::create(ctx_,32));
      head_batches_.push_back(std::make_unique<KernelBatch>(std::move(value)));
      selected=head_batches_.back().get();
      ZERO_ASSIGN(builder,ModelGpu::create(ctx_,*selected,target,head_step,1));
      staged_heads_.push_back(std::move(builder));
      head_builder=&staged_heads_.back();
    }
    auto& batch=*selected;
    ZERO_CHECK(mtp_markov_state(batch,{*context_,weights_->recurrent_sparse,weights_->recurrent_bias,
        weights_->embedding,*states_[step-1],*states_[step],*latents_[step],draft_tokens_,params_},
        {c.rank,c.vocab,vocab_},step));
    ZERO_ASSIGN(correction,head_builder->dense("mtp hidden projection",*latents_[step],hidden_out,1));
    ZERO_ASSIGN(combined,make(size_t(c.hidden)*sizeof(float)));
    head_inputs_[step]=combined;
    ZERO_CHECK(mtp_direct_input(batch,*head_input_,*correction,*combined,step,c.hidden));
    ZERO_ASSIGN(scores,head_proxy() ? record_proxy_head(batch,*combined,head,target.softcap)
        : head_builder->lm_head(*combined,head,1,vocab_,"mtp direct lm head"));
    if (!scores.partials) return failure("direct MTP head did not produce selection partials",ErrorCode::internal);
    step_logits_[step]=scores.logits;
    ZERO_CHECK(mtp_direct_pick(batch,*scores.partials,draft_tokens_,step,scores.partial_count));
    if (staged_) {
      ZERO_ASSIGN(scratch,mtp_head_confidence(ctx_,batch,*scores.logits,draft_tokens_,*confidences_,step,vocab_));
      storage_.push_back(std::move(scratch));
      ZERO_CHECK(batch.prepare(0,true));
    }
  }
  return {};
}
}

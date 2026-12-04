#include "mtp_gpu.hpp"
#include "specialization_ids.hpp"
#include "q2_head_proxy.hpp"

#include <algorithm>
#include <cstring>
#include <chrono>
#include <cmath>

namespace zero {
namespace {
// Target graphs are at most this wide.
constexpr uint32_t kTargetRows = INKLING_EXPERT_PREFILL_BATCH;
// ModelStep: past, count, greedy row, reserved, then ids and tau per row.
constexpr size_t kStepWords = 4 + 2 * INKLING_EXPERT_PREFILL_BATCH;

Result<Buffer> zeroed(VkDeviceContext& ctx, size_t bytes) {
  ZERO_ASSIGN(buffer, kernel_buffer(ctx, bytes));
  std::memset(buffer.mapped(), 0, bytes);
  return buffer;
}
}

MtpDrafter::MtpDrafter(VkDeviceContext& ctx, MtpConfig config, KernelBatch batch,
                       uint32_t positions, uint32_t vocab, uint32_t drafts)
    : ctx_(ctx), config_(std::move(config)), batch_(std::move(batch)), positions_(positions),
      vocab_(vocab), drafts_(drafts) {}

Result<std::unique_ptr<MtpDrafter>> MtpDrafter::create(VkDeviceContext& ctx, const MtpModel& model,
    const ModelConfig& target, ModelMatrix embedding, ModelMatrix embedding_norm, ModelMatrix head,
    uint32_t positions, uint32_t vocab, uint32_t drafts, bool staged,const Q2HeadProxy* proxy,uint32_t short_drafts) {
  const auto& c = model.config();
  if (c.block != INKLING_PREFILL_BATCH || !positions || positions > target.context ||
      !vocab || vocab > c.vocab || c.q_heads % c.kv_heads || !drafts || drafts >= c.block ||
      (short_drafts!=2 && short_drafts!=3))
    return failure("unsupported DSpark block size, context or vocabulary", ErrorCode::unsupported);
  ZERO_ASSIGN(batch, KernelBatch::create(ctx, 96));
  std::unique_ptr<MtpDrafter> out(new MtpDrafter(ctx, c, std::move(batch), positions, vocab, drafts));
  out->staged_=staged;
  out->short_drafts_=short_drafts;
  if (proxy) {
    if (!staged || head.type!=GgufType::Q8_0 || proxy->k!=head.k || proxy->n!=head.n)
      return failure("Q2 head proxy needs staged Q8 drafting",ErrorCode::unsupported);
    ZERO_ASSIGN(payload,kernel_upload<uint32_t>(ctx,proxy->payload));
    ZERO_ASSIGN(scales,kernel_upload<uint32_t>(ctx,proxy->scales));
    out->proxy_payload_=std::move(payload);out->proxy_scales_=std::move(scales);
  }
  ZERO_ASSIGN(weights, MtpGpuWeights::create(ctx, model, target, head, positions + c.block));
  out->weights_ = std::move(weights);
  ZERO_CHECK(out->allocate_state());
  ZERO_CHECK(out->record_draft(target, embedding, embedding_norm, head));
  return out;
}

MtpCache MtpDrafter::cache(uint32_t layer) const {
  const auto& c = caches_[layer];
  return {c.keys, c.values, c.capacity};
}

Result<const Buffer*> MtpDrafter::make(size_t bytes) {
  ZERO_ASSIGN(buffer, zeroed(ctx_, bytes));
  storage_.push_back(std::move(buffer));
  return &storage_.back();
}

Status MtpDrafter::allocate_state() {
  const auto& c = config_;
  const size_t kv_bytes = size_t(c.kv_heads) * c.head_dim * sizeof(float);
  for (uint32_t l = 0; l < c.layers; ++l) {
    // A local layer keeps its window and one block; others keep every position.
    const uint32_t capacity = (c.is_local(l) ? std::min(positions_, c.window) : positions_) + c.block;
    ZERO_ASSIGN(keys, zeroed(ctx_, capacity * kv_bytes));
    ZERO_ASSIGN(values, zeroed(ctx_, capacity * kv_bytes));
    caches_.push_back({std::move(keys), std::move(values), capacity});
  }
  ZERO_ASSIGN(context, zeroed(ctx_, size_t(kTargetRows) * 2 * c.hidden * sizeof(uint16_t)));
  markov_context_ = std::move(context);
  ZERO_ASSIGN(params, zeroed(ctx_, sizeof(MtpParams))); params_ = std::move(params);
  ZERO_ASSIGN(step, zeroed(ctx_, kStepWords * sizeof(uint32_t))); step_ = std::move(step);
  ZERO_ASSIGN(tokens, zeroed(ctx_, size_t(c.block) * sizeof(int32_t))); draft_tokens_ = std::move(tokens);
  ZERO_ASSIGN(bank, zeroed(ctx_, sizeof(int32_t))); bank_ = std::move(bank);
  return {};
}

Status MtpDrafter::record_context(KernelBatch& batch, std::span<const Buffer* const> taps,
                                  const Buffer& step, uint32_t width) {
  const auto& c = config_;
  const uint32_t rows = (width + 7) / 8 * 8, h = c.hidden;
  const MtpHeads heads{c.q_heads, c.kv_heads, c.head_dim};
  const size_t kv = size_t(c.kv_heads) * c.head_dim;
  if (!width || width > kTargetRows) return failure("invalid draft context width");
  for (uint32_t kind = 0; kind <= c.layers; ++kind) {
    // The last mix is the Markov head's context.
    const Buffer* mixed = &markov_context_;
    if (kind < c.layers) {
      ZERO_ASSIGN(buffer, make(size_t(rows) * 2 * h * sizeof(uint16_t)));
      mixed = buffer;
    }
    const auto& norm = kind < c.layers ? weights_->layers[kind].dflare_norm : weights_->markov_norm;
    ZERO_CHECK(mtp_mix(batch, taps, weights_->alpha[kind], norm, *mixed, width, h));
    if (kind == c.layers) break;
    const auto& layer = weights_->layers[kind];
    ZERO_ASSIGN(projected, make(size_t(rows) * 2 * kv * sizeof(float)));
    ZERO_CHECK(mtp_dense(batch, *mixed, layer.context, *projected, width, h, uint32_t(2 * kv)));
    ZERO_CHECK(mtp_context_qk(batch, heads, *projected, layer.k_norm_context, weights_->rope,
                              cache(kind), step, width));
  }
  return {};
}

Result<std::span<const int32_t>> MtpDrafter::draft(uint32_t anchor, uint32_t past, uint32_t f_row,
                                                  bool profile) {
  if (staged_) {
    if (profile) return failure("staged MTP per-dispatch profiling is not supported",ErrorCode::unsupported);
    return staged_draft(anchor,past,f_row,drafts_,{},{});
  }
  if (!past || past > positions_ || f_row >= kTargetRows || anchor >= config_.vocab)
    return failure("draft anchor needs a committed target context");
  *params_.data<MtpParams>() = {past, config_.block, f_row, anchor};
  auto* step = step_.data<uint32_t>();
  step[0] = past;
  step[1] = config_.block;
  step[2] = 0;
  std::fill_n(step + 4, INKLING_EXPERT_PREFILL_BATCH, anchor);
  ZERO_CHECK(batch_.run(profile));
  const std::span<const int32_t> tokens{draft_tokens_.data<int32_t>(), drafts_};
  if (std::ranges::any_of(tokens, [&](int32_t t) { return t < 0 || uint32_t(t) >= vocab_; }))
    return failure("GPU drafted an invalid token", ErrorCode::validation);
  return tokens;
}

Result<std::span<const int32_t>> MtpDrafter::staged_draft(uint32_t anchor,uint32_t past,
    uint32_t f_row,uint32_t maximum,const Pick& pick,const Extend& extend) {
  if (!staged_ || !maximum || maximum>drafts_ || !past || past>positions_ ||
      f_row>=kTargetRows || anchor>=config_.vocab)
    return failure("invalid staged MTP request");
  *params_.data<MtpParams>()={past,config_.block,f_row,anchor};
  auto* step=step_.data<uint32_t>();
  step[0]=past;step[1]=config_.block;step[2]=0;
  std::fill_n(step+4,INKLING_EXPERT_PREFILL_BATCH,anchor);
  ZERO_CHECK(batch_.run());
  head_ms_=0;
  uint32_t count=0;
  for (;count<maximum;++count) {
    if (count==short_drafts_ && extend && !extend()) break;
    const auto started=std::chrono::steady_clock::now();
    ZERO_CHECK(head_batches_[count]->run());
    if (pick) {
      ZERO_ASSIGN(token,pick(count+1,{step_logits_[count+1]->data<float>(),vocab_}));
      if (token<0 || uint32_t(token)>=vocab_) return failure("sampled draft is outside vocabulary");
      // The completed submission published mapped logits. The next submission
      // acquires this host-written token before its recurrent Markov read.
      draft_tokens_.data<int32_t>()[count]=token;
    }
    head_ms_+=std::chrono::duration<double,std::milli>(std::chrono::steady_clock::now()-started).count();
  }
  const std::span<const int32_t> tokens{draft_tokens_.data<int32_t>(),count};
  if (std::ranges::any_of(tokens,[&](int32_t t){return t<0 || uint32_t(t)>=vocab_;}))
    return failure("staged GPU draft produced an invalid token",ErrorCode::validation);
  return tokens;
}

Result<double> MtpDrafter::step_confidence(uint32_t step) const {
  if (!staged_ || !confidences_ || !step || step>drafts_) return failure("invalid draft confidence step");
  const double value=confidences_->data<float>()[step-1];
  if (!std::isfinite(value) || value<=0 || value>1) return failure("invalid draft confidence",ErrorCode::validation);
  return value;
}
Result<int32_t> MtpDrafter::step_token(uint32_t step) const {
  if (!step || step>drafts_) return failure("invalid draft token step");
  const auto token=draft_tokens_.data<int32_t>()[step-1];
  if (token<0 || uint32_t(token)>=vocab_) return failure("invalid draft token",ErrorCode::validation);
  return token;
}

void MtpDrafter::reset() {
  for (auto& cache : caches_)
    for (const Buffer* ring : {&cache.keys, &cache.values}) std::memset(ring->mapped(), 0, ring->size());
  std::memset(markov_context_.mapped(), 0, markov_context_.size());
}

Result<const Buffer*> MtpDrafter::step_logits(uint32_t step) const {
  if (step>=step_logits_.size() || !step_logits_[step]) return failure("invalid draft logit step");
  return step_logits_[step];
}
Result<const Buffer*> MtpDrafter::step_head_input(uint32_t step) const {
  if (step>=head_inputs_.size() || !head_inputs_[step]) return failure("invalid draft head-input step");
  return head_inputs_[step];
}

bool MtpDrafter::state_clear() const {
  const auto zero = [](const Buffer& buffer) {
    const std::span words(buffer.data<uint32_t>(), buffer.size() / sizeof(uint32_t));
    return std::ranges::all_of(words, [](uint32_t word) { return word == 0; });
  };
  return zero(markov_context_) && std::ranges::all_of(caches_, [&](const Cache& cache) {
    return zero(cache.keys) && zero(cache.values);
  });
}
}

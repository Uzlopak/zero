#include "mtp_gpu.hpp"
#include "specialization_ids.hpp"

#include <algorithm>
#include <cstring>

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
    uint32_t positions, uint32_t vocab, uint32_t drafts) {
  const auto& c = model.config();
  if (c.block != INKLING_PREFILL_BATCH || !positions || positions > target.context ||
      !vocab || vocab > c.vocab || c.q_heads % c.kv_heads || !drafts || drafts >= c.block)
    return failure("unsupported DSpark block size, context or vocabulary", ErrorCode::unsupported);
  ZERO_ASSIGN(batch, KernelBatch::create(ctx, 96));
  std::unique_ptr<MtpDrafter> out(new MtpDrafter(ctx, c, std::move(batch), positions, vocab, drafts));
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

void MtpDrafter::reset() {
  for (auto& cache : caches_)
    for (const Buffer* ring : {&cache.keys, &cache.values}) std::memset(ring->mapped(), 0, ring->size());
  std::memset(markov_context_.mapped(), 0, markov_context_.size());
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

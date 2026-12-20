#include "qwen-asr/decoder.hpp"
#include <algorithm>

namespace zero::asr {
Result<Prompt> decoder_prompt(uint32_t audio_rows) {
  if (!audio_rows || audio_rows > 65536 - 16) return failure("invalid ASR prompt length");
  Prompt p{{151644, 8948, 198, 151645, 198, 151644, 872, 198, 151669}, 9, {}};
  p.ids.insert(p.ids.end(), audio_rows, 151676);
  p.ids.insert(p.ids.end(), {151670, 151645, 198, 151644, 77091, 198});
  return p;
}
Result<DecoderState> DecoderState::create(ZeContext& ctx, const Prompt& prompt, uint32_t audio_rows,
                                          uint32_t budget, uint32_t capacity, DecoderMode mode, Storage* storage) {
  const size_t n = prompt.ids.size(), offset = prompt.audio_offset;
  if (!budget || capacity > 65536 || n > capacity || budget > capacity - n || !offset || !audio_rows ||
      offset >= n || audio_rows >= n - offset || prompt.ids[offset - 1] != 151669 ||
      prompt.ids[offset + audio_rows] != 151670)
    return failure("invalid ASR decoder span or budget");
  for (size_t i = 0; i < n; ++i) {
    auto id = prompt.ids[i];
    if (id < 0 || id >= 151705 || ((id == 151676) != (i >= offset && i < offset + audio_rows)))
      return failure("invalid ASR token or audio slot");
  }
  DecoderState s;
  s.mode_ = mode;
  s.offset_ = uint32_t(offset);
  s.audio_ = audio_rows;
  s.rows_ = uint32_t(n);
  const uint32_t total = s.rows_ + budget;
  // Bound score scratch at 8 MiB even for the longest supported context.
  s.tile_ = std::min({128u, s.rows_, 131072u / s.rows_});
  auto allocate = [&](ZeBuffer& buf, size_t bytes) -> Status {
    ZERO_ASSIGN(b, ZeBuffer::create(ctx, bytes, ZeMemory::device_unfilled));
    buf = std::move(b);
    return {};
  };
  ZERO_CHECK(allocate(s.ids_, n * 4));
  ZERO_CHECK(ctx.copy(s.ids_.mapped(), prompt.ids.data(), n * 4));
  const bool full = mode != DecoderMode::block;
  ZERO_CHECK(allocate(s.hidden_, (full ? total : n + 1) * 2048));
  if (storage && mode != DecoderMode::tiled) return failure("streaming requires the tiled ASR decoder");
  s.slots_ = storage ? std::min(capacity, (total + 255u) & ~255u) : total;
  if (storage && !storage->layers_.empty()) {
    const auto& keys = storage->layers_.front().keys;
    if (keys.allocation_context() != s.ids_.allocation_context()) return failure("foreign ASR KV allocation");
    s.kv_ = std::move(storage->layers_);
    s.previous_audio_ = storage->audio_rows_;
  }
  // Streaming learns how much of the old KV is valid only after the new mel peak is known.
  if (!storage) ZERO_CHECK(s.prepare_kv(ctx, 0));
  if (full) {
    ZERO_CHECK(allocate(s.output_, mode == DecoderMode::logits ? 151936 * 2 : (151936 / 16) * 8));
    ZERO_CHECK(allocate(s.selected_, budget * 4));
  }
  ZERO_CHECK(allocate(s.work_, s.tile_ * 6144 * 2));
  ZERO_CHECK(allocate(s.temp_, s.tile_ * 3072 * 2));
  // Cached steps only need a single query, even with a large token budget.
  if (total > 512) {
    const auto scores = std::max(total, s.rows_ > 512 ? s.tile_ * s.rows_ : 0u);
    ZERO_CHECK(allocate(s.scores_, scores * 16 * 4));
  }
  return s;
}
Status DecoderState::prepare_kv(ZeContext& ctx, uint32_t reused_rows) {
  if (reused_rows > previous_audio_ || reused_rows % 104 || reused_rows >= audio_)
    return failure("invalid cached audio prefix");
  resume_ = reused_rows ? offset_ + reused_rows : 0;
  const size_t bytes = size_t(slots_) * 2048;
  if (!kv_.empty() && kv_.front().keys.size() >= bytes) return {};
  if (!resume_) kv_.clear();
  kv_.resize(mode_ == DecoderMode::block ? 1 : 28);
  // Each K/V row is 1024 BF16 values. Copy only the fixed prompt and stable audio,
  // retiring one buffer at a time after the synchronous device-to-device copy.
  const size_t prefix = size_t(resume_) * 2048;
  for (auto& layer : kv_) {
    for (auto* buffer : {&layer.keys, &layer.values}) {
      if (prefix > buffer->size()) return failure("ASR KV prefix exceeds previous capacity");
      ZERO_ASSIGN(next, ZeBuffer::create(ctx, bytes, ZeMemory::device_unfilled));
      if (prefix) ZERO_CHECK(ctx.copy(next.mapped(), buffer->mapped(), prefix));
      *buffer = std::move(next);
    }
  }
  return {};
}
Result<uint32_t> DecoderState::token(ZeContext& ctx, uint32_t index) const {
  if (index >= selected_.size() / 4) return failure("ASR token index exceeds budget");
  uint32_t id;
  ZERO_CHECK(ctx.copy(&id, selected_.data<uint32_t>() + index, 4));
  if (id >= 151705) return failure("ASR selected a padded vocabulary entry", ErrorCode::validation);
  return id;
}
Result<ZeBuffer> DecoderState::audio_view() const {
  return ZeBuffer::view(hidden_, offset_ * 2048, audio_ * 2048);
}
} // namespace zero::asr

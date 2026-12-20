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
                                          uint32_t budget, uint32_t capacity, DecoderMode mode) {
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
  s.kv_.resize(full ? 28 : 1);
  for (auto& cache : s.kv_) {
    ZERO_CHECK(allocate(cache.keys, total * 2048));
    ZERO_CHECK(allocate(cache.values, total * 2048));
  }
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

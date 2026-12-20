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
                                          uint32_t budget, uint32_t capacity) {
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
  s.offset_ = uint32_t(offset);
  s.audio_ = audio_rows;
  s.rows_ = uint32_t(n);
  const uint32_t total = s.rows_ + budget;
  // Bound score scratch at 8 MiB even for the longest supported context.
  s.tile_ = std::min({128u, s.rows_, 131072u / total});
  auto allocate = [&](ZeBuffer& buf, size_t bytes) -> Status {
    ZERO_ASSIGN(b, ZeBuffer::create(ctx, bytes, ZeMemory::device_unfilled));
    buf = std::move(b);
    return {};
  };
  ZERO_CHECK(allocate(s.ids_, n * 4));
  ZERO_CHECK(ctx.copy(s.ids_.mapped(), prompt.ids.data(), n * 4));
  ZERO_CHECK(allocate(s.hidden_, (n + 1) * 2048));
  ZERO_CHECK(allocate(s.keys_, total * 2048));
  ZERO_CHECK(allocate(s.values_, total * 2048));
  ZERO_CHECK(allocate(s.work_, s.tile_ * 6144 * 2));
  ZERO_CHECK(allocate(s.temp_, s.tile_ * 3072 * 2));
  if (total > 512) ZERO_CHECK(allocate(s.scores_, s.tile_ * 16 * total * 4));
  return s;
}
Result<ZeBuffer> DecoderState::audio_view() const {
  return ZeBuffer::view(hidden_, offset_ * 2048, audio_ * 2048);
}
} // namespace zero::asr

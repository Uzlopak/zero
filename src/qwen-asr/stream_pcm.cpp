#include "qwen-asr/stream_pcm.hpp"
#include "qwen-asr/pcm.hpp"
#include <algorithm>
#include <utility>

namespace zero::asr {
namespace {
[[nodiscard]] Status reserve(ZeContext& ctx, ZeBuffer& buffer, size_t required) {
  if (buffer.size() >= required) return {};
  const size_t grown = std::min<size_t>(UINT32_MAX, std::max(required, buffer.size() * 2));
  ZERO_ASSIGN(next, ZeBuffer::create(ctx, grown, ZeMemory::device_unfilled));
  buffer = std::move(next);
  return {};
}
} // namespace

Status StreamPcm::append(ZeContext& ctx, ZeBatch& batch, const ZeKernel& convert, const audio::Pcm16View& pcm) {
  if (pcm.sample_rate != 16000 || (pcm.channels != 1 && pcm.channels != 2) ||
      pcm.stride != pcm.channels * 2 || pcm.bytes.size() != size_t(pcm.frames) * pcm.stride ||
      pcm.frames < 201 || pcm.frames <= samples_ || (samples_ && pcm.channels != channels_) ||
      (samples_ && wave_.allocation_context() != ctx.context()) || convert.info().name != "asr_pcm16_to_f32")
    return failure("invalid ASR PCM stream append", ErrorCode::validation);

  const uint32_t stable = samples_ < 201 ? 0 : (samples_ - 40) / 160;
  const uint32_t first = stable > 2 ? stable - 2 : 0;
  const size_t first_sample = size_t(first) * 160;
  const size_t old_first = size_t(first_frame_) * 160;
  const size_t retained = size_t(samples_) - first_sample;
  const size_t new_samples = size_t(pcm.frames) - samples_;
  const size_t upload = new_samples * pcm.stride;
  const size_t wave_bytes = (size_t(pcm.frames) - first_sample) * sizeof(float);
  if (first_sample < old_first || upload > UINT32_MAX || wave_bytes > UINT32_MAX)
    return failure("ASR PCM stream extent exceeds supported limits", ErrorCode::validation);

  ZERO_CHECK(reserve(ctx, input_, upload));
  ZERO_CHECK(upload_pcm16(ctx, input_, pcm.bytes.subspan(size_t(samples_) * pcm.stride, upload)));
  ZERO_CHECK(reserve(ctx, spare_, wave_bytes));
  if (retained) {
    const auto* old = static_cast<const uint8_t*>(wave_.mapped()) + (first_sample - old_first) * sizeof(float);
    ZERO_CHECK(ctx.copy(spare_.mapped(), old, retained * sizeof(float)));
  }
  std::swap(wave_, spare_);
  ZERO_ASSIGN(destination, ZeBuffer::view(wave_, retained * sizeof(float), new_samples * sizeof(float)));
  ZERO_CHECK(record_pcm16(batch, convert, input_, destination, uint32_t(new_samples), pcm.channels));
  samples_ = pcm.frames;
  channels_ = pcm.channels;
  first_frame_ = first;
  uploaded_bytes_ = uint32_t(upload);
  return {};
}
} // namespace zero::asr

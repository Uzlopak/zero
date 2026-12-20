#include "qwen-asr/stream_features.hpp"
#include <algorithm>
#include <limits>

namespace zero::asr {
namespace {
[[nodiscard]] Status reserve(ZeContext& ctx, ZeBuffer& buffer, size_t bytes) {
  if (buffer.size() >= bytes) return {};
  size_t capacity = std::max<size_t>(buffer.size(), 512);
  while (capacity < bytes) capacity *= 2;
  ZERO_ASSIGN(next, ZeBuffer::create(ctx, capacity, ZeMemory::device_unfilled));
  buffer = std::move(next);
  return {};
}
} // namespace

size_t StreamFeatures::retained_bytes() const {
  return power_.size() + flags_.size() + tail_.size() + raw_.size() + mel_.size() + maximum_.size();
}

Status StreamFeatures::update(ZeContext& ctx, ZeBatch& batch, const FeatureKernels& k, const StreamFeatureInputs& in,
                              uint32_t samples, uint32_t first_frame) {
  if (samples < 201) return failure("ASR feature reflection requires at least 201 samples", ErrorCode::validation);
  const uint32_t frames = samples / 160;
  if (uint64_t(frames) * 128 > UINT32_MAX || uint64_t(frames) * 201 > UINT32_MAX || first_frame >= frames ||
      (first_frame && (uint64_t(first_frame) + 2 > frames_ || first_frame + 2 > frames)) ||
      (first_frame && frames < frames_))
    return failure("invalid incremental ASR feature range", ErrorCode::validation);
  const uint32_t local_samples = samples - first_frame * 160;
  const uint32_t local_frames = frames - first_frame;
  const uint32_t skip = first_frame ? 2 : 0;
  const uint32_t start = first_frame + skip, count = local_frames - skip;
  if (local_samples < 201 || in.wave.size() / 4 < local_samples || in.hann.size() < 400 * 4 ||
      in.filters.size() < 201 * 128 * 4 || in.twiddles.size() < 201 * 400 * 2 * 4 ||
      in.ranges.size() < 128 * 2 * 4 || in.taps.size() < 128 * 9 * 4)
    return failure("invalid incremental ASR feature buffers", ErrorCode::validation);
  for (const auto* b : {&in.wave, &in.hann, &in.filters, &in.twiddles, &in.ranges, &in.taps})
    if (b->allocation_context() != ctx.context())
      return failure("incremental ASR feature context mismatch", ErrorCode::validation);
  for (const auto* b : {&power_, &flags_, &tail_, &raw_, &mel_, &maximum_})
    if (b->size() && b->allocation_context() != ctx.context())
      return failure("incremental ASR feature context mismatch", ErrorCode::validation);

  computed_frames_ = 0;
  if (!count) {
    if (batch.size()) {
      ZERO_CHECK(batch.prepare());
      ZERO_CHECK(batch.run());
    }
    return {};
  }
  frames_ = 0;
  ZERO_CHECK(reserve(ctx, power_, size_t(local_frames) * 201 * 4));
  ZERO_CHECK(reserve(ctx, flags_, size_t(count) * 4));
  ZERO_CHECK(reserve(ctx, tail_, size_t(count) * 128 * 4));
  ZERO_CHECK(reserve(ctx, mel_, size_t(frames) * 128 * 4));
  ZERO_CHECK(reserve(ctx, maximum_, 4));
  if (raw_.size() / 512 < frames) {
    size_t capacity = std::max<size_t>(raw_.size() / 512, 1);
    while (capacity < frames) capacity *= 2;
    ZERO_ASSIGN(next, ZeBuffer::create(ctx, capacity * 512, ZeMemory::device_unfilled));
    if (start)
      ZERO_CHECK(ctx.copy_rows(next.mapped(), capacity * 4, raw_.mapped(), raw_.size() / 128, size_t(start) * 4, 128));
    raw_ = std::move(next);
  }
  ZERO_ASSIGN(power, ZeBuffer::view(power_, size_t(skip) * 201 * 4, size_t(count) * 201 * 4));
  constexpr uint32_t group = 64;
  batch.set_section("asr.stft.incremental");
  ZERO_CHECK(batch.add("asr_stft_power", k.power, {1, local_frames, 1}, {256, 1, 1},
                       {in.wave, in.hann, in.twiddles, power_, ZeArg::u32(local_samples), ZeArg::u32(local_frames)}));
  batch.set_section("asr.mel.incremental");
  ZERO_CHECK(batch.add("asr_mel_validate", k.validate, {(count + 63) / 64, 1, 1}, {group, 1, 1},
                       {power, flags_, ZeArg::u32(count)}));
  ZERO_CHECK(batch.add("asr_mel_log_sparse", k.mel, {(count + 7) / 8, 128, 1}, {8, 1, 1},
                       {power, in.filters, in.ranges, in.taps, flags_, tail_, ZeArg::u32(count)}));
  ZERO_CHECK(batch.prepare());
  ZERO_CHECK(batch.run());
  const size_t raw_pitch = raw_.size() / 128;
  ZERO_CHECK(ctx.copy_rows(raw_.data<uint8_t>() + size_t(start) * 4, raw_pitch, tail_.mapped(), size_t(count) * 4,
                           size_t(count) * 4, 128));
  ZERO_CHECK(ctx.copy_rows(mel_.mapped(), size_t(frames) * 4, raw_.mapped(), raw_pitch, size_t(frames) * 4, 128));
  ZERO_ASSIGN(scale, ZeBatch::create(ctx, 2));
  const uint32_t mel_count = frames * 128;
  ZERO_CHECK(scale.add("asr_mel_max_vec4", k.maximum, {1, 1, 1}, {256, 1, 1},
                       {mel_, maximum_, ZeArg::u32(mel_count)}));
  ZERO_CHECK(scale.add("asr_mel_scale", k.scale, {(mel_count + 63) / 64, 1, 1}, {group, 1, 1},
                       {mel_, maximum_, ZeArg::u32(mel_count)}));
  ZERO_CHECK(scale.prepare());
  ZERO_CHECK(scale.run());
  frames_ = frames;
  computed_frames_ = local_frames;
  return {};
}
} // namespace zero::asr

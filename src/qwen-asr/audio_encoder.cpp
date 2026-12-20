#include "qwen-asr/audio_encoder.hpp"
#include "qwen-asr/config.hpp"
#include "qwen-asr/encoder.hpp"
#include "qwen-asr/feature_constants.hpp"
#include "qwen-asr/features.hpp"
#include "qwen-asr/mel_sparse.hpp"
#include "qwen-asr/pcm.hpp"
#include "qwen-asr/stem.hpp"
#include <cmath>
#include <limits>
#include <optional>

namespace zero::asr {
namespace {
template <class T> [[nodiscard]] Result<ZeBuffer> upload(ZeContext& ctx, const T& data) {
  const size_t bytes = data.size() * sizeof(*data.data());
  ZERO_ASSIGN(buffer, ZeBuffer::create(ctx, bytes, ZeMemory::device_unfilled));
  ZERO_CHECK(ctx.copy(buffer.mapped(), data.data(), bytes));
  return buffer;
}
} // namespace

Result<uint32_t> audio_encoder_rows(size_t samples) {
  if (samples < 201)
    return failure("ASR frontend needs at least 201 samples for reflection", ErrorCode::validation);
  if (samples > UINT32_MAX)
    return failure("ASR audio sample count exceeds the supported limit", ErrorCode::validation);
  ZERO_ASSIGN(rows, encoder_rows(uint32_t(samples) / 160));
  if (rows > 65536) return failure("ASR audio exceeds the encoder row limit", ErrorCode::validation);
  return rows;
}

struct AudioEncoder::State {
  ZeContext* ctx{};
  std::optional<Stem> stem;
  std::optional<Encoder> encoder;
  std::optional<Qwen4ZeKernel> convert, stft, validate, log, reduce, scale;
  ZeBuffer hann, dense, twiddles, ranges, taps;
};
AudioEncoder::AudioEncoder(std::unique_ptr<State> state) : state_(std::move(state)) {
}
AudioEncoder::~AudioEncoder() = default;
AudioEncoder::AudioEncoder(AudioEncoder&&) noexcept = default;
AudioEncoder& AudioEncoder::operator=(AudioEncoder&&) noexcept = default;

Result<AudioEncoder> AudioEncoder::load(ZeContext& ctx, const std::string& dir, const SafeTensorsFile& file) {
  auto state = std::make_unique<State>();
  state->ctx = &ctx;
  ZERO_ASSIGN(tensors, stem_tensors(file));
  ZERO_ASSIGN(stem, Stem::create(ctx, dir, tensors));
  state->stem.emplace(std::move(stem));
  ZERO_ASSIGN(encoder, Encoder::load(ctx, dir, file, EncoderStage::tower, Encoder::production_windows_per_group));
  state->encoder.emplace(std::move(encoder));
#define LOAD_KERNEL(member, name)                                                                                 \
  do {                                                                                                            \
    ZERO_ASSIGN(k, Qwen4ZeKernel::load(ctx, dir, name));                                                          \
    state->member.emplace(std::move(k));                                                                          \
  } while (false)
  LOAD_KERNEL(convert, "asr_pcm16_to_f32");
  LOAD_KERNEL(stft, "asr_stft_power");
  LOAD_KERNEL(validate, "asr_mel_validate");
  LOAD_KERNEL(log, "asr_mel_log_sparse");
  LOAD_KERNEL(reduce, "asr_mel_max_vec4");
  LOAD_KERNEL(scale, "asr_mel_scale");
#undef LOAD_KERNEL
  const auto filters = mel_filters();
  ZERO_ASSIGN(sparse, sparse_mel_filters(filters));
#define UPLOAD(member, data)                                                                                      \
  do {                                                                                                            \
    ZERO_ASSIGN(b, upload(ctx, data));                                                                            \
    state->member = std::move(b);                                                                                 \
  } while (false)
  UPLOAD(hann, hann_window());
  UPLOAD(dense, filters);
  UPLOAD(twiddles, feature_twiddles());
  UPLOAD(ranges, sparse.ranges);
  UPLOAD(taps, sparse.taps);
#undef UPLOAD
  return AudioEncoder(std::move(state));
}

uint32_t stable_audio_rows(uint32_t samples, float previous_peak, float current_peak) {
  // The final STFT window in an 800-hop block reads through sample 128039.
  // Any new mel peak changes the clipping floor, including in the oldest frames.
  if (samples < 40 || !std::isfinite(current_peak) || previous_peak != current_peak) return 0;
  return ((samples - 40) / 128000) * 104;
}

Status AudioEncoder::encode(const audio::Pcm16View& pcm, const ZeBuffer& output, WindowHistory* history) {
  if (!state_) return failure("ASR audio encoder was moved from");
  if (pcm.sample_rate != 16000) return failure("ASR audio encoder requires 16 kHz PCM16", ErrorCode::unsupported);
  if ((pcm.channels != 1 && pcm.channels != 2) || pcm.stride != pcm.channels * 2 ||
      pcm.bytes.size() != size_t(pcm.frames) * pcm.stride)
    return failure("invalid interleaved ASR PCM16 shape", ErrorCode::validation);
  ZERO_ASSIGN(rows, audio_encoder_rows(pcm.frames));
  return run(&pcm, {}, pcm.frames, rows, output, history);
}
Status AudioEncoder::encode(std::span<const float> mono, const ZeBuffer& output) {
  if (!state_) return failure("ASR audio encoder was moved from");
  ZERO_ASSIGN(rows, audio_encoder_rows(mono.size()));
  for (float value : mono)
    if (!std::isfinite(value)) return failure("ASR audio samples must be finite", ErrorCode::validation);
  return run(nullptr, mono, uint32_t(mono.size()), rows, output);
}

Status AudioEncoder::run(const audio::Pcm16View* pcm, std::span<const float> mono, uint32_t samples, uint32_t rows,
                         const ZeBuffer& output, WindowHistory* history) {
  auto& s = *state_;
  auto& ctx = *s.ctx;
  if (output.allocation_context() != s.hann.allocation_context() || output.size() < size_t(rows) * 1024 * 2 ||
      output.size() > UINT32_MAX || reinterpret_cast<uintptr_t>(output.mapped()) % 2)
    return failure("invalid ASR audio output buffer", ErrorCode::validation);
  const uint32_t frames = samples / 160;
  const auto alloc = [&](size_t bytes) { return ZeBuffer::create(ctx, bytes, ZeMemory::device_unfilled); };
  ZERO_ASSIGN(wave, alloc(size_t(samples) * 4));
  std::optional<ZeBuffer> input;
  if (pcm) {
    ZERO_ASSIGN(b, upload(ctx, pcm->bytes));
    input.emplace(std::move(b));
  } else
    ZERO_CHECK(ctx.copy(wave.mapped(), mono.data(), mono.size_bytes()));
  ZERO_ASSIGN(power, alloc(size_t(frames) * 201 * 4));
  ZERO_ASSIGN(mel, alloc(size_t(frames) * 128 * 4));
  ZERO_ASSIGN(maximum, alloc(4));
  ZERO_ASSIGN(flags, alloc(size_t(frames) * 4));
  const uint32_t capacity = 5 + (pcm ? 1 : 0) + 4 * ((frames + 99) / 100) + s.encoder->dispatches(rows);
  ZERO_ASSIGN(batch, ZeBatch::create(ctx, history ? 6 : capacity));
  if (pcm) ZERO_CHECK(record_pcm16(batch, s.convert->kernel, *input, wave, samples, pcm->channels));
  ZERO_CHECK(record_features(
      batch, {s.stft->kernel, s.validate->kernel, s.log->kernel, s.reduce->kernel, s.scale->kernel},
      {wave, s.hann, s.dense, s.twiddles, power, mel, maximum, s.ranges, s.taps, flags}, samples));
  const auto project = [&](ZeBatch& graph, uint32_t skip) -> Status {
    if (skip >= rows) return failure("invalid ASR stream window count");
    ZERO_ASSIGN(encoded, alloc(size_t(rows - skip) * 896 * 2));
    ZERO_ASSIGN(dst, ZeBuffer::view(output, size_t(skip) * 2048, size_t(rows - skip) * 2048));
    ZERO_CHECK(s.stem->record(graph, mel, encoded, frames, skip));
    ZERO_CHECK(s.encoder->record(graph, encoded, dst, rows - skip));
    ZERO_CHECK(graph.prepare());
    return graph.run();
  };
  if (!history) return project(batch, 0);
  ZERO_CHECK(batch.prepare());
  ZERO_CHECK(batch.run());
  float peak;
  ZERO_CHECK(ctx.copy(&peak, maximum.mapped(), sizeof(peak)));
  const uint32_t skip = stable_audio_rows(history->samples, history->peak, peak);
  if (skip >= rows) return failure("ASR stream must append new audio");
  ZERO_ASSIGN(tower, ZeBatch::create(ctx, 4 * ((frames + 99) / 100 - (skip / 104) * 8) +
                                              s.encoder->dispatches(rows - skip)));
  ZERO_CHECK(project(tower, skip));
  *history = {samples, peak, skip};
  return {};
}
} // namespace zero::asr

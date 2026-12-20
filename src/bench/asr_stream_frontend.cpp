#include "audio/wav_file.hpp"
#include "qwen-asr/feature_constants.hpp"
#include "qwen-asr/mel_sparse.hpp"
#include "qwen-asr/pcm.hpp"
#include "qwen-asr/stream.hpp"
#include "qwen-asr/stream_frontend.hpp"
#include "runner/kernel.hpp"
#include <algorithm>
#include <chrono>
#include <format>
#include <iostream>
#include <optional>
#include <vector>

namespace {
using namespace zero;
using Clock = std::chrono::steady_clock;
template<class T> [[nodiscard]] Result<ZeBuffer> upload(ZeContext& ctx, const T& data) {
  ZERO_ASSIGN(buffer, ZeBuffer::create(ctx, data.size() * sizeof(data[0]), ZeMemory::device_unfilled));
  ZERO_CHECK(ctx.copy(buffer.mapped(), data.data(), buffer.size()));
  return buffer;
}
struct Constants { ZeBuffer hann, filters, twiddles, ranges, taps; };
struct FullOutput { ZeBuffer mel, maximum; };

[[nodiscard]] Result<FullOutput> full(ZeContext& ctx, const ZeKernel& convert, const asr::FeatureKernels& kernels,
                                      const Constants& c, const audio::Pcm16View& pcm) {
  const uint32_t frames = pcm.frames / 160;
  ZERO_ASSIGN(input, ZeBuffer::create(ctx, pcm.bytes.size(), ZeMemory::device_unfilled));
  ZERO_CHECK(asr::upload_pcm16(ctx, input, pcm.bytes));
  ZERO_ASSIGN(wave, ZeBuffer::create(ctx, size_t(pcm.frames) * 4, ZeMemory::device_unfilled));
  ZERO_ASSIGN(power, ZeBuffer::create(ctx, size_t(frames) * 201 * 4, ZeMemory::device_unfilled));
  ZERO_ASSIGN(mel, ZeBuffer::create(ctx, size_t(frames) * 128 * 4, ZeMemory::device_unfilled));
  ZERO_ASSIGN(maximum, ZeBuffer::create(ctx, 4, ZeMemory::device_unfilled));
  ZERO_ASSIGN(flags, ZeBuffer::create(ctx, size_t(frames) * 4, ZeMemory::device_unfilled));
  ZERO_ASSIGN(batch, ZeBatch::create(ctx, 6));
  ZERO_CHECK(asr::record_pcm16(batch, convert, input, wave, pcm.frames, pcm.channels));
  ZERO_CHECK(asr::record_features(batch, kernels,
                                  {wave, c.hann, c.filters, c.twiddles, power, mel, maximum, c.ranges, c.taps, flags},
                                  pcm.frames));
  ZERO_CHECK(batch.prepare());
  ZERO_CHECK(batch.run());
  return FullOutput{std::move(mel), std::move(maximum)};
}

[[nodiscard]] Status incremental(ZeContext& ctx, const ZeKernel& convert, const asr::FeatureKernels& kernels,
                                 const Constants& c, asr::StreamFrontend& stream, const audio::Pcm16View& pcm) {
  ZERO_ASSIGN(batch, ZeBatch::create(ctx, 4));
  ZERO_CHECK(stream.pcm.append(ctx, batch, convert, pcm));
  return stream.features.update(ctx, batch, kernels,
                                {stream.pcm.wave(), c.hann, c.filters, c.twiddles, c.ranges, c.taps},
                                pcm.frames, stream.pcm.first_frame());
}

[[nodiscard]] Status verify(ZeContext& ctx, const FullOutput& full_output, const asr::StreamFrontend& stream,
                            uint32_t samples, uint32_t previous, uint32_t stride) {
  const size_t count = size_t(samples / 160) * 128;
  if (full_output.mel.size() != count * 4 || stream.features.mel().size() < count * 4 ||
      stream.pcm.samples() != samples || stream.pcm.uploaded_bytes() != size_t(samples - previous) * stride)
    return failure("frontend output shape or upload count mismatch", ErrorCode::validation);
  std::vector<uint32_t> expected(count), actual(count);
  uint32_t expected_peak, actual_peak;
  ZERO_CHECK(ctx.copy(expected.data(), full_output.mel.mapped(), count * 4));
  ZERO_CHECK(ctx.copy(actual.data(), stream.features.mel().mapped(), count * 4));
  ZERO_CHECK(ctx.copy(&expected_peak, full_output.maximum.mapped(), 4));
  ZERO_CHECK(ctx.copy(&actual_peak, stream.features.maximum().mapped(), 4));
  if (expected != actual || expected_peak != actual_peak) {
    size_t errors = 0, first = 0, last = 0;
    for (size_t i = 0; i < count; ++i) {
      if (expected[i] == actual[i]) continue;
      if (!errors) first = i;
      last = i;
      ++errors;
    }
    if (!errors)
      return failure(std::format("frontend mismatch samples={} mel_errors=0 peaks={:08x}/{:08x}", samples,
                                 expected_peak, actual_peak), ErrorCode::validation);
    return failure(std::format("frontend mismatch samples={} mel_errors={} first={} channel={} frame={} "
                               "expected={:08x} actual={:08x} last={} peaks={:08x}/{:08x}",
                               samples, errors, first, first / (samples / 160), first % (samples / 160),
                               expected[first], actual[first], last, expected_peak, actual_peak), ErrorCode::validation);
  }
  const uint32_t computed = stream.features.computed_frames();
  const uint32_t first = stream.pcm.first_frame(), frames = samples / 160;
  const uint32_t expected_computed = first && first + 2 == frames ? 0 : frames - first;
  if (computed != expected_computed)
    return failure("frontend STFT count mismatch", ErrorCode::validation);
  return {};
}

[[nodiscard]] Status measure(ZeContext& ctx, const ZeKernel& convert, const asr::FeatureKernels& kernels,
                             const Constants& c, const audio::Pcm16View& pcm, uint32_t run, bool warmup) {
  asr::StreamFrontend stream;
  uint32_t previous = 0, index = 0;
  while (previous < pcm.frames) {
    const uint32_t samples = std::min(pcm.frames - previous, asr::Stream::interval) + previous;
    auto prefix = pcm;
    prefix.frames = samples;
    prefix.bytes = pcm.bytes.first(size_t(samples) * pcm.stride);
    double full_ms = 0, incremental_ms = 0;
    const auto full_run = [&]() -> Result<FullOutput> {
      const auto begin = Clock::now();
      ZERO_ASSIGN(output, full(ctx, convert, kernels, c, prefix));
      full_ms = std::chrono::duration<double, std::milli>(Clock::now() - begin).count();
      return output;
    };
    const auto incremental_run = [&]() -> Status {
      const auto begin = Clock::now();
      ZERO_CHECK(incremental(ctx, convert, kernels, c, stream, prefix));
      incremental_ms = std::chrono::duration<double, std::milli>(Clock::now() - begin).count();
      return {};
    };
    // Alternate on both run and update to avoid a fixed execution-order advantage.
    std::optional<FullOutput> output;
    if ((run + index) % 2 == 0) {
      ZERO_ASSIGN(result, full_run());
      output.emplace(std::move(result));
      ZERO_CHECK(incremental_run());
    } else {
      ZERO_CHECK(incremental_run());
      ZERO_ASSIGN(result, full_run());
      output.emplace(std::move(result));
    }
    ZERO_CHECK(verify(ctx, *output, stream, samples, previous, pcm.stride));
    std::cout << std::format("{},{},{},{},{:.6f},{:.6f},{},{},{},{},{}\n", warmup ? "warmup" : "run", run,
                             index, samples, full_ms, incremental_ms, prefix.bytes.size(),
                             stream.pcm.uploaded_bytes(), samples / 160, stream.features.computed_frames(),
                             stream.pcm.retained_bytes() + stream.features.retained_bytes());
    if (!std::cout) return failure("cannot write frontend benchmark result", ErrorCode::io);
    previous = samples;
    ++index;
  }
  return {};
}

[[nodiscard]] Status run(int argc, char** argv) {
  if (argc != 4) return failure("usage: asr_stream_frontend_bench KERNELS WAV RUNS");
  ZERO_ASSIGN(runs, parse_number<uint32_t>(argv[3], "runs"));
  if (!runs || runs > 1000) return failure("runs must be between 1 and 1000");
  ZERO_ASSIGN(wav, audio::WavFile::open(argv[2]));
  auto pcm = wav.pcm();
  if (pcm.sample_rate != 16000 || pcm.frames < 201 || pcm.frames > asr::Stream::maximum)
    return failure("expected 16 kHz PCM16 WAV between 201 and 19200000 frames");
  const std::vector<uint8_t> aligned_pcm(pcm.bytes.begin(), pcm.bytes.end());
  pcm.bytes = aligned_pcm;
  ZERO_ASSIGN(ctx, ZeContext::create(false));
  const std::string dir = argv[1];
  ZERO_ASSIGN(convert, Qwen4ZeKernel::load(*ctx, dir, "asr_pcm16_to_f32"));
  ZERO_ASSIGN(power, Qwen4ZeKernel::load(*ctx, dir, "asr_stft_power"));
  ZERO_ASSIGN(validate, Qwen4ZeKernel::load(*ctx, dir, "asr_mel_validate"));
  ZERO_ASSIGN(mel, Qwen4ZeKernel::load(*ctx, dir, "asr_mel_log_sparse"));
  ZERO_ASSIGN(maximum, Qwen4ZeKernel::load(*ctx, dir, "asr_mel_max_vec4"));
  ZERO_ASSIGN(scale, Qwen4ZeKernel::load(*ctx, dir, "asr_mel_scale"));
  const asr::FeatureKernels kernels{power.kernel, validate.kernel, mel.kernel, maximum.kernel, scale.kernel};
  const auto filters = asr::mel_filters();
  ZERO_ASSIGN(sparse, asr::sparse_mel_filters(filters));
  ZERO_ASSIGN(hann, upload(*ctx, asr::hann_window()));
  ZERO_ASSIGN(dense, upload(*ctx, filters));
  ZERO_ASSIGN(twiddles, upload(*ctx, asr::feature_twiddles()));
  ZERO_ASSIGN(ranges, upload(*ctx, sparse.ranges));
  ZERO_ASSIGN(taps, upload(*ctx, sparse.taps));
  const Constants constants{std::move(hann), std::move(dense), std::move(twiddles), std::move(ranges), std::move(taps)};
  std::cout << "phase,run,update,samples,full_ms,incremental_ms,full_upload_bytes,incremental_upload_bytes,full_stft_frames,incremental_stft_frames,retained_bytes\n";
  ZERO_CHECK(measure(*ctx, convert.kernel, kernels, constants, pcm, 0, true));
  for (uint32_t i = 0; i < runs; ++i) ZERO_CHECK(measure(*ctx, convert.kernel, kernels, constants, pcm, i, false));
  return {};
}
} // namespace
int main(int argc, char** argv) {
  const auto status = run(argc, argv);
  if (!status) std::cerr << "asr_stream_frontend_bench: " << status.error().message << '\n';
  return status ? 0 : 1;
}

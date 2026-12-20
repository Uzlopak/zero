#include "audio/wav.hpp"
#include "core/status.hpp"
#include "qwen-asr/feature_constants.hpp"
#include "qwen-asr/features.hpp"
#include "qwen-asr/mel_sparse.hpp"
#include "qwen-asr/pcm.hpp"
#include "ze/module.hpp"

#include <chrono>
#include <cstdio>
#include <cstring>
#include <fstream>
#include <cmath>
#include <numbers>

namespace {
using namespace zero;
using Clock = std::chrono::steady_clock;
[[nodiscard]] Status run(const std::string& dir, const std::string& baseline_path, const std::string& candidate_path,
                         const std::string& wav_path, uint32_t samples) {
  std::ifstream file(wav_path, std::ios::binary | std::ios::ate);
  if (!file) return failure("cannot open WAV", ErrorCode::io);
  const auto length = file.tellg();
  if (length <= 0) return failure("empty WAV", ErrorCode::validation);
  std::vector<uint8_t> file_bytes(size_t(length), 0);
  file.seekg(0); file.read(reinterpret_cast<char*>(file_bytes.data()), length);
  if (!file) return failure("cannot read WAV", ErrorCode::io);
  ZERO_ASSIGN(pcm, audio::parse_wav(file_bytes, UINT32_MAX));
  if (pcm.channels != 1 || pcm.sample_rate != 16000 || samples < 201)
    return failure("feature comparison needs 16 kHz mono PCM16");
  std::vector<uint8_t> input(size_t(samples) * 2);
  for (size_t i = 0; i < input.size(); ++i) input[i] = pcm.bytes[i % pcm.bytes.size()];
  ZERO_ASSIGN(ctx, ZeContext::create(false));
  ZERO_ASSIGN(pcm_module, ZeModule::load(*ctx, dir + "/asr_pcm16_to_f32.bin"));
  ZERO_ASSIGN(power_module, ZeModule::load(*ctx, baseline_path));
  ZERO_ASSIGN(scale_module, ZeModule::load(*ctx, dir + "/asr_mel_scale.bin"));
  ZERO_ASSIGN(candidate_module, ZeModule::load(*ctx, candidate_path));
  ZERO_ASSIGN(validate_module, ZeModule::load(*ctx, dir + "/asr_mel_validate.bin"));
  ZERO_ASSIGN(max_opt_module, ZeModule::load(*ctx, dir + "/asr_mel_max_vec4.bin"));
  ZERO_ASSIGN(pcm_kernel, pcm_module.kernel("asr_pcm16_to_f32"));
  ZERO_ASSIGN(power_kernel, power_module.kernel("asr_stft_power"));
  ZERO_ASSIGN(scale_kernel, scale_module.kernel("asr_mel_scale"));
  ZERO_ASSIGN(candidate, candidate_module.kernel("asr_stft_power"));
  ZERO_ASSIGN(sparse_module, ZeModule::load(*ctx, dir + "/asr_mel_log_sparse.bin"));
  ZERO_ASSIGN(sparse, sparse_module.kernel("asr_mel_log_sparse"));
  ZERO_ASSIGN(validate, validate_module.kernel("asr_mel_validate"));
  ZERO_ASSIGN(max_opt, max_opt_module.kernel("asr_mel_max_vec4"));
  const auto hann = asr::hann_window();
  const auto filters = asr::mel_filters();
  ZERO_ASSIGN(compact, asr::sparse_mel_filters(filters));
  std::vector<float> twiddles(201 * 400 * 2);
  for (size_t bin = 0; bin < 201; ++bin) for (size_t j = 0; j < 400; ++j) {
    const double phase = -2.0 * std::numbers::pi_v<double> * double(bin * j) / 400.0;
    twiddles[(bin * 400 + j) * 2] = float(std::cos(phase));
    twiddles[(bin * 400 + j) * 2 + 1] = float(std::sin(phase));
  }
  const auto twiddles_trial = asr::feature_twiddles();
  const uint32_t frames = samples / 160, power_count = frames * 201, mel_count = frames * 128;
  ZERO_ASSIGN(staging, ZeBuffer::create(*ctx, input.size(), ZeMemory::host));
  ZERO_ASSIGN(device_pcm, ZeBuffer::create(*ctx, input.size(), ZeMemory::device_unfilled));
  ZERO_ASSIGN(wave, ZeBuffer::create(*ctx, size_t(samples) * 4, ZeMemory::device_unfilled));
  ZERO_ASSIGN(dhann, ZeBuffer::create(*ctx, hann.size() * 4, ZeMemory::device_unfilled));
  ZERO_ASSIGN(dfilters, ZeBuffer::create(*ctx, filters.size() * 4, ZeMemory::device_unfilled));
  ZERO_ASSIGN(dtwiddles, ZeBuffer::create(*ctx, twiddles.size() * 4, ZeMemory::device_unfilled));
  ZERO_ASSIGN(dtwiddles_trial, ZeBuffer::create(*ctx, twiddles_trial.size() * 4, ZeMemory::device_unfilled));
  ZERO_ASSIGN(power, ZeBuffer::create(*ctx, size_t(power_count) * 4, ZeMemory::device_unfilled));
  ZERO_ASSIGN(mel, ZeBuffer::create(*ctx, size_t(mel_count) * 4, ZeMemory::device_unfilled));
  ZERO_ASSIGN(maximum, ZeBuffer::create(*ctx, 4, ZeMemory::device_unfilled));
  ZERO_ASSIGN(ranges, ZeBuffer::create(*ctx, compact.ranges.size() * 4, ZeMemory::device_unfilled));
  ZERO_ASSIGN(taps, ZeBuffer::create(*ctx, compact.taps.size() * 4, ZeMemory::device_unfilled));
  ZERO_ASSIGN(flags, ZeBuffer::create(*ctx, size_t(frames) * 4, ZeMemory::device_unfilled));
  ZERO_CHECK(ctx->copy(dhann.mapped(), hann.data(), dhann.size()));
  ZERO_CHECK(ctx->copy(dfilters.mapped(), filters.data(), dfilters.size()));
  ZERO_CHECK(ctx->copy(dtwiddles.mapped(), twiddles.data(), dtwiddles.size()));
  ZERO_CHECK(ctx->copy(dtwiddles_trial.mapped(), twiddles_trial.data(), dtwiddles_trial.size()));
  ZERO_CHECK(ctx->copy(ranges.mapped(), compact.ranges.data(), ranges.size()));
  ZERO_CHECK(ctx->copy(taps.mapped(), compact.taps.data(), taps.size()));
  const auto record = [&](ZeBatch& batch, bool use_trial) -> Status {
    ZERO_CHECK(asr::record_pcm16(batch, pcm_kernel, device_pcm, wave, samples, 1));
    ZERO_CHECK(batch.add("stft", use_trial ? candidate : power_kernel, use_trial ? std::array<uint32_t,3>{1, frames, 1} : std::array<uint32_t,3>{1 + (power_count - 1) / 64, 1, 1}, use_trial ? std::array<uint32_t,3>{256, 1, 1} : std::array<uint32_t,3>{64, 1, 1},
        {wave, dhann, use_trial ? dtwiddles_trial : dtwiddles, power, ZeArg::u32(samples), ZeArg::u32(frames)}));
    ZERO_CHECK(batch.add("validate", validate, {1 + (frames - 1) / 64, 1, 1}, {64, 1, 1},
        {power, flags, ZeArg::u32(frames)}));
    ZERO_CHECK(batch.add("mel_sparse", sparse, {1 + (frames - 1) / 8, 128, 1}, {8, 1, 1},
        {power, dfilters, ranges, taps, flags, mel, ZeArg::u32(frames)}));
    ZERO_CHECK(batch.add("max", max_opt, {1, 1, 1}, {256, 1, 1},
        {mel, maximum, ZeArg::u32(mel_count)}));
    ZERO_CHECK(batch.add("scale", scale_kernel, {1 + (mel_count - 1) / 64, 1, 1}, {64, 1, 1},
        {mel, maximum, ZeArg::u32(mel_count)}));
    return batch.prepare();
  };
  ZERO_ASSIGN(base, ZeBatch::create(*ctx, 6));
  ZERO_ASSIGN(trial, ZeBatch::create(*ctx, 6));
  ZERO_CHECK(record(base, false)); ZERO_CHECK(record(trial, true));
  std::memcpy(staging.mapped(), input.data(), input.size());
  ZERO_CHECK(ctx->copy(device_pcm.mapped(), staging.mapped(), input.size()));
  ZERO_CHECK(base.run());
  std::vector<uint32_t> expected(mel_count), actual(mel_count);
  ZERO_CHECK(ctx->copy(expected.data(), mel.mapped(), mel.size()));
  ZERO_CHECK(trial.run());
  ZERO_CHECK(ctx->copy(actual.data(), mel.mapped(), mel.size()));
  if (expected != actual) return failure("full feature-chain output differs bitwise", ErrorCode::validation);
  for (int round = 0; round < 8; ++round) {
    for (int pos = 0; pos < 4; ++pos) {
      const bool use_trial = (pos == 1 || pos == 2) != (round % 2 != 0);
      const auto begin = Clock::now();
      std::memcpy(staging.mapped(), input.data(), input.size());
      ZERO_CHECK(ctx->copy(device_pcm.mapped(), staging.mapped(), input.size()));
      ZERO_CHECK((use_trial ? trial : base).run());
      const double ms = std::chrono::duration<double, std::milli>(Clock::now() - begin).count();
      std::printf("{\"samples\":%u,\"frames\":%u,\"round\":%d,\"position\":%d,"
                  "\"arm\":\"%s\",\"ms\":%.6f,\"pcm_staging_bytes\":%zu,"
                  "\"power_bytes\":%zu,\"mel_bytes\":%zu,\"constant_bytes\":%zu,"
                  "\"flag_bytes\":%zu,\"compact_bytes\":%zu}\n",
                  samples, frames, round, pos, use_trial ? "trial" : "baseline", ms, input.size(),
                  power.size(), mel.size(), dhann.size() + dfilters.size() + dtwiddles.size(),
                  flags.size(), ranges.size() + taps.size());
      std::fflush(stdout);
    }
  }
  return {};
}
}
int main(int argc, char** argv) {
  if (argc != 6) {
    std::fprintf(stderr, "usage: asr_stft_chain KERNEL_DIR BASELINE_STFT CANDIDATE_STFT WAV SAMPLES\n"); return 2;
  }
  auto count = zero::parse_number<uint32_t>(argv[5], "samples");
  if (!count || *count > 960000) return 2;
  auto status = run(argv[1], argv[2], argv[3], argv[4], *count);
  if (!status) { std::fprintf(stderr, "%s\n", status.error().message.c_str()); return 1; }
}

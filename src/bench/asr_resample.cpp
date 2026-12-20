#include "audio/wav.hpp"
#include "core/status.hpp"
#include "qwen-asr/feature_constants.hpp"
#include "qwen-asr/features.hpp"
#include "qwen-asr/mel_sparse.hpp"
#include "qwen-asr/resample.hpp"
#include "ze/module.hpp"

#include <algorithm>
#include <bit>
#include <chrono>
#include <cstdio>
#include <fstream>

namespace {
using namespace zero;
using Clock = std::chrono::steady_clock;
[[nodiscard]] Status run(const std::string& dir, const std::string& path, uint32_t rate,
                         uint32_t channels, uint32_t frames) {
  std::ifstream file(path, std::ios::binary | std::ios::ate);
  if (!file) return failure("cannot open PCM fixture", ErrorCode::io);
  auto length = file.tellg();
  if (length <= 0 || size_t(length) % (channels * 2)) return failure("invalid PCM fixture", ErrorCode::validation);
  std::vector<uint8_t> seed(size_t(length), 0); file.seekg(0);
  file.read(reinterpret_cast<char*>(seed.data()), length);
  if (!file) return failure("cannot read PCM fixture", ErrorCode::io);
  std::vector<uint8_t> input(size_t(frames) * channels * 2);
  for (size_t i = 0; i < input.size(); ++i) input[i] = seed[i % seed.size()];
  std::vector<uint8_t>().swap(seed);
  audio::Pcm16View pcm{input, rate, channels, channels * 2, frames};
  const uint32_t samples = static_cast<uint32_t>((uint64_t(frames) * 16000 + rate - 1) / rate);
  if (samples < 201) return failure("resampled fixture too short", ErrorCode::validation);
  ZERO_ASSIGN(reference, asr::resample_pcm16(pcm, samples, frames));
  ZERO_ASSIGN(candidate, asr::resample_pcm16(pcm, samples, 4096));
  if (reference.size() != candidate.size()) return failure("resampling output length differs", ErrorCode::validation);
  for (size_t i = 0; i < reference.size(); ++i)
    if (std::bit_cast<uint32_t>(reference[i]) != std::bit_cast<uint32_t>(candidate[i]))
      return failure("resampling output differs bitwise", ErrorCode::validation);
  ZERO_ASSIGN(ctx, ZeContext::create(false));
  ZERO_ASSIGN(pm, ZeModule::load(*ctx, dir + "/asr_stft_power.bin"));
  ZERO_ASSIGN(vm, ZeModule::load(*ctx, dir + "/asr_mel_validate.bin"));
  ZERO_ASSIGN(mm, ZeModule::load(*ctx, dir + "/asr_mel_log_sparse.bin"));
  ZERO_ASSIGN(xm, ZeModule::load(*ctx, dir + "/asr_mel_max_vec4.bin"));
  ZERO_ASSIGN(sm, ZeModule::load(*ctx, dir + "/asr_mel_scale.bin"));
  ZERO_ASSIGN(power_kernel, pm.kernel("asr_stft_power")); ZERO_ASSIGN(validate, vm.kernel("asr_mel_validate"));
  ZERO_ASSIGN(mel_kernel, mm.kernel("asr_mel_log_sparse")); ZERO_ASSIGN(max_kernel, xm.kernel("asr_mel_max_vec4"));
  ZERO_ASSIGN(scale, sm.kernel("asr_mel_scale"));
  auto hann = asr::hann_window(); auto filters = asr::mel_filters(); auto twiddles = asr::feature_twiddles();
  ZERO_ASSIGN(compact, asr::sparse_mel_filters(filters));
  const uint32_t mel_frames = samples / 160;
  ZERO_ASSIGN(wave, ZeBuffer::create(*ctx, size_t(samples) * 4, ZeMemory::device_unfilled));
  ZERO_ASSIGN(dhann, ZeBuffer::create(*ctx, hann.size() * 4, ZeMemory::device_unfilled));
  ZERO_ASSIGN(dfilters, ZeBuffer::create(*ctx, filters.size() * 4, ZeMemory::device_unfilled));
  ZERO_ASSIGN(dtwiddles, ZeBuffer::create(*ctx, twiddles.size() * 4, ZeMemory::device_unfilled));
  ZERO_ASSIGN(power, ZeBuffer::create(*ctx, size_t(mel_frames) * 201 * 4, ZeMemory::device_unfilled));
  ZERO_ASSIGN(mel, ZeBuffer::create(*ctx, size_t(mel_frames) * 128 * 4, ZeMemory::device_unfilled));
  ZERO_ASSIGN(maximum, ZeBuffer::create(*ctx, 4, ZeMemory::device_unfilled));
  ZERO_ASSIGN(ranges, ZeBuffer::create(*ctx, compact.ranges.size() * 4, ZeMemory::device_unfilled));
  ZERO_ASSIGN(taps, ZeBuffer::create(*ctx, compact.taps.size() * 4, ZeMemory::device_unfilled));
  ZERO_ASSIGN(flags, ZeBuffer::create(*ctx, size_t(mel_frames) * 4, ZeMemory::device_unfilled));
  ZERO_CHECK(ctx->copy(dhann.mapped(), hann.data(), dhann.size()));
  ZERO_CHECK(ctx->copy(dfilters.mapped(), filters.data(), dfilters.size()));
  ZERO_CHECK(ctx->copy(dtwiddles.mapped(), twiddles.data(), dtwiddles.size()));
  ZERO_CHECK(ctx->copy(ranges.mapped(), compact.ranges.data(), ranges.size()));
  ZERO_CHECK(ctx->copy(taps.mapped(), compact.taps.data(), taps.size()));
  ZERO_ASSIGN(batch, ZeBatch::create(*ctx, 5));
  ZERO_CHECK(asr::record_features(batch, {power_kernel,validate,mel_kernel,max_kernel,scale},
                                  {wave,dhann,dfilters,dtwiddles,power,mel,maximum,ranges,taps,flags}, samples));
  ZERO_CHECK(batch.prepare());
  ZERO_CHECK(ctx->copy(wave.mapped(), reference.data(), wave.size())); ZERO_CHECK(batch.run());
  std::vector<uint32_t> expected(mel.size() / 4), actual(mel.size() / 4);
  ZERO_CHECK(ctx->copy(expected.data(), mel.mapped(), mel.size()));
  ZERO_CHECK(ctx->copy(wave.mapped(), candidate.data(), wave.size())); ZERO_CHECK(batch.run());
  ZERO_CHECK(ctx->copy(actual.data(), mel.mapped(), mel.size()));
  if (expected != actual) return failure("resampled features differ bitwise", ErrorCode::validation);
  std::vector<float>().swap(reference); std::vector<float>().swap(candidate);
  std::vector<uint32_t>().swap(expected); std::vector<uint32_t>().swap(actual);
  for (int round = 0; round < 8; ++round) for (int position = 0; position < 4; ++position) {
    const bool bounded = (position == 1 || position == 2) != (round % 2 != 0);
    const auto start = Clock::now();
    ZERO_ASSIGN(result, asr::resample_pcm16(pcm, samples, bounded ? 4096 : frames));
    ZERO_CHECK(ctx->copy(wave.mapped(), result.data(), wave.size())); ZERO_CHECK(batch.run());
    const double ms = std::chrono::duration<double, std::milli>(Clock::now() - start).count();
    std::printf("{\"frames\":%u,\"samples\":%u,\"channels\":%u,\"rate\":%u,\"round\":%d,\"position\":%d,\"arm\":\"%s\",\"ms\":%.6f,\"input_bytes\":%zu,\"output_bytes\":%zu,\"scratch_bytes\":%zu}\n",
                frames,samples,channels,rate,round,position,bounded ? "bounded" : "full",ms,input.size(),
                size_t(samples)*4,(bounded ? std::min<size_t>(4096,frames) : frames)*4);
    std::fflush(stdout);
  }
  return {};
}
}
int main(int argc, char** argv) {
  if (argc != 6) { std::fprintf(stderr,"usage: asr_resample KERNEL_DIR PCM16 RATE CHANNELS FRAMES\n"); return 2; }
  auto rate=zero::parse_number<uint32_t>(argv[3],"rate"), channels=zero::parse_number<uint32_t>(argv[4],"channels");
  auto frames=zero::parse_number<uint32_t>(argv[5],"frames");
  if (!rate || !channels || !frames || *rate < 8000 || *rate > 192000 || !*frames ||
      (*channels != 1 && *channels != 2) || *frames > 12000000) return 2;
  auto result=run(argv[1],argv[2],*rate,*channels,*frames);
  if (!result) { std::fprintf(stderr,"%s\n",result.error().message.c_str()); return 1; }
}

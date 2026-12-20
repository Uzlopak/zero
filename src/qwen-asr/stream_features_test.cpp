#include "qwen-asr/stream_features.hpp"
#include "qwen-asr/feature_constants.hpp"
#include "qwen-asr/mel_sparse.hpp"
#include "core/test_support.hpp"
#include "ze/module.hpp"
#include <algorithm>
#include <bit>
#include <cmath>
#include <cstdio>

namespace {
using namespace zero;
template<class T> ZeBuffer upload(ZeContext& ctx, const T& data) {
  auto buffer = test_value(ZeBuffer::create(ctx, data.size() * sizeof(data[0]), ZeMemory::device_unfilled));
  test_ok(ctx.copy(buffer.mapped(), data.data(), buffer.size()));
  return buffer;
}
void run(ZeContext& ctx, const asr::FeatureKernels& k, const asr::StreamFeatureInputs& in,
         asr::StreamFeatures& stream, const std::vector<float>& wave, uint32_t first) {
  const uint32_t samples = uint32_t(wave.size()), frames = samples / 160;
  test_ok(ctx.copy(in.wave.mapped(), wave.data() + size_t(first) * 160, (samples - first * 160) * 4));
  auto incremental = test_value(ZeBatch::create(ctx, 3));
  test_ok(stream.update(ctx, incremental, k, in, samples, first));
  const uint32_t expected_work = first && first + 2 == frames ? 0 : frames - first;
  test_require(stream.computed_frames() == expected_work, "STFT work includes the halo");
  auto full_wave = upload(ctx, wave);
  auto power = test_value(ZeBuffer::create(ctx, size_t(frames) * 201 * 4, ZeMemory::device_unfilled));
  auto mel = test_value(ZeBuffer::create(ctx, size_t(frames) * 128 * 4, ZeMemory::device_unfilled));
  auto max = test_value(ZeBuffer::create(ctx, 4, ZeMemory::device_unfilled));
  auto flags = test_value(ZeBuffer::create(ctx, size_t(frames) * 4, ZeMemory::device_unfilled));
  auto batch = test_value(ZeBatch::create(ctx, 5));
  test_ok(asr::record_features(batch, k, {full_wave, in.hann, in.filters, in.twiddles, power, mel, max,
                                          in.ranges, in.taps, flags}, samples));
  test_ok(batch.prepare());
  test_ok(batch.run());
  std::vector<uint32_t> expected(size_t(frames) * 128), actual(expected.size());
  uint32_t expected_max, actual_max;
  test_ok(ctx.copy(expected.data(), mel.mapped(), expected.size() * 4));
  test_ok(ctx.copy(actual.data(), stream.mel().mapped(), actual.size() * 4));
  test_ok(ctx.copy(&expected_max, max.mapped(), 4));
  test_ok(ctx.copy(&actual_max, stream.maximum().mapped(), 4));
  if (actual != expected || actual_max != expected_max) {
    const auto mismatch = std::mismatch(actual.begin(), actual.end(), expected.begin());
    if (mismatch.first != actual.end()) {
      const size_t index = size_t(mismatch.first - actual.begin());
      std::fprintf(stderr, "samples=%u first=%u channel=%zu frame=%zu got=%08x expected=%08x\n",
                   samples, first, index / frames, index % frames, *mismatch.first, *mismatch.second);
    }
    std::fprintf(stderr, "peak got=%08x expected=%08x\n", actual_max, expected_max);
  }
  test_require(actual == expected && actual_max == expected_max, "incremental mel and peak match full replay bits");
}
}
int main(int argc, char** argv) {
  using namespace zero;
  test_require(argc == 2, "usage: stream_features_test KERNEL_DIR");
  auto ctx = test_value(ZeContext::create(false));
  const std::string dir(argv[1]);
  auto a = test_value(ZeModule::load(*ctx, dir + "/asr_stft_power.bin"));
  auto b = test_value(ZeModule::load(*ctx, dir + "/asr_mel_validate.bin"));
  auto c = test_value(ZeModule::load(*ctx, dir + "/asr_mel_log_sparse.bin"));
  auto d = test_value(ZeModule::load(*ctx, dir + "/asr_mel_max_vec4.bin"));
  auto e = test_value(ZeModule::load(*ctx, dir + "/asr_mel_scale.bin"));
  auto ka = test_value(a.kernel("asr_stft_power")), kb = test_value(b.kernel("asr_mel_validate"));
  auto kc = test_value(c.kernel("asr_mel_log_sparse")), kd = test_value(d.kernel("asr_mel_max_vec4"));
  auto ke = test_value(e.kernel("asr_mel_scale"));
  const asr::FeatureKernels k{ka, kb, kc, kd, ke};
  const auto hann = asr::hann_window();
  const auto filters = asr::mel_filters();
  const auto compact = test_value(asr::sparse_mel_filters(filters));
  const auto twiddles = asr::feature_twiddles();
  auto h = upload(*ctx, hann), f = upload(*ctx, filters), t = upload(*ctx, twiddles);
  auto r = upload(*ctx, compact.ranges), p = upload(*ctx, compact.taps);
  auto wave = test_value(ZeBuffer::create(*ctx, 102400 * 4, ZeMemory::device_unfilled));
  const asr::StreamFeatureInputs in{wave, h, f, t, r, p};
  asr::StreamFeatures stream;
  std::vector<float> samples;
  uint32_t previous_max = 0;
  for (uint32_t n : {201u, 319u, 320u, 321u, 799u, 800u, 801u, 1000u, 1001u,
                     1599u, 1600u, 1601u, 3201u, 6400u}) {
    const uint32_t previous = uint32_t(samples.size() / 160);
    const uint32_t first = n == 1001 ? previous - 2 : (previous > 3 ? previous - 3 : 0);
    const auto old = samples.size();
    samples.resize(n);
    for (size_t i = old; i < samples.size(); ++i)
      samples[i] = float(int((i * 73) % 257) - 128) / 2048.f;
    if (n == 3201) samples.back() = 32.f;
    run(*ctx, k, in, stream, samples, first);
    uint32_t current_max;
    test_ok(ctx->copy(&current_max, stream.maximum().mapped(), 4));
    if (n == 3201) test_require(current_max != previous_max, "late impulse changes peak");
    previous_max = current_max;
  }
  test_require(stream.retained_bytes() < 4 * 1024 * 1024, "bounded geometric storage");
  asr::StreamFeatures long_stream;
  std::vector<float> long_samples;
  for (uint32_t n : {32000u, 64000u, 96000u, 96001u, 102400u}) {
    const uint32_t previous_samples = uint32_t(long_samples.size());
    const uint32_t stable = previous_samples < 201 ? 0 : (previous_samples - 40) / 160;
    const uint32_t first = stable > 2 ? stable - 2 : 0;
    const size_t old = long_samples.size();
    long_samples.resize(n);
    constexpr float amplitudes[] = {0.0001f, 0.003f, 0.04f, 0.5f, 0.012f, 0.8f};
    for (size_t i = old; i < long_samples.size(); ++i) {
      const float amplitude = amplitudes[(i / 2303) % 6];
      long_samples[i] = amplitude * float(int((i * 73 + i / 113) % 2049) - 1024) / 1024.f;
    }
    run(*ctx, k, in, long_stream, long_samples, first);
  }
  test_require(long_stream.retained_bytes() < 8 * 1024 * 1024, "bounded long-stream storage");
  auto bad = test_value(ZeBatch::create(*ctx, 3));
  test_require(!stream.update(*ctx, bad, k, in, 200, 0), "reject too few samples");
  test_require(!stream.update(*ctx, bad, k, in, uint32_t(samples.size()), 100), "reject invalid start frame");
}

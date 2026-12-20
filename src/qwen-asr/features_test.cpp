#include "qwen-asr/features.hpp"
#include "qwen-asr/feature_constants.hpp"
#include "qwen-asr/feature_compare.hpp"
#include "qwen-asr/mel_sparse.hpp"
#include "core/test_support.hpp"
#include "ze/module.hpp"

#include <bit>
#include <algorithm>
#include <cstdio>
#include <cstdlib>
#include <fstream>
#include <limits>
#include <cmath>
#include <numbers>

namespace {
using namespace zero;
std::vector<float> read_floats(const std::string& path) {
  std::ifstream input(path, std::ios::binary | std::ios::ate);
  test_require(bool(input), "open feature fixture");
  const auto bytes = input.tellg();
  test_require(bytes >= 0 && bytes % 4 == 0, "feature fixture length");
  std::vector<float> result(size_t(bytes) / 4);
  input.seekg(0);
  input.read(reinterpret_cast<char*>(result.data()), bytes);
  test_require(bool(input), "read feature fixture");
  return result;
}
void check(ZeContext& ctx, const asr::FeatureKernels& kernels, const ZeBuffer& hann, const ZeBuffer& filters,
           const ZeBuffer& twiddles, const ZeBuffer& ranges, const ZeBuffer& taps,
           const std::vector<float>& samples, std::span<const float> expected, bool fixture = false) {
  test_require(samples.size() <= std::numeric_limits<uint32_t>::max(), "feature input length");
  const uint32_t n = static_cast<uint32_t>(samples.size());
  const uint32_t frames = n / 160;
  auto wave = test_value(ZeBuffer::create(ctx, samples.size() * 4, ZeMemory::device_unfilled));
  auto power = test_value(ZeBuffer::create(ctx, size_t(frames) * 201 * 4, ZeMemory::device_unfilled));
  auto output = test_value(ZeBuffer::create(ctx, size_t(frames) * 128 * 4, ZeMemory::device_unfilled));
  auto max = test_value(ZeBuffer::create(ctx, 4, ZeMemory::device_unfilled));
  auto flags = test_value(ZeBuffer::create(ctx, size_t(frames) * 4, ZeMemory::device_unfilled));
  test_ok(ctx.copy(wave.mapped(), samples.data(), samples.size() * 4));
  auto batch = test_value(ZeBatch::create(ctx, 5));
  test_ok(asr::record_features(batch, kernels, {wave, hann, filters, twiddles, power, output, max, ranges, taps, flags}, n));
  test_ok(batch.prepare());
  test_ok(batch.run());
  std::vector<float> actual(size_t(frames) * 128);
  test_ok(ctx.copy(actual.data(), output.mapped(), actual.size() * 4));
  if (fixture) {
    if (const char* path = std::getenv("ZERO_ASR_FEATURE_OUTPUT")) {
      test_require(path[0] == '/', "feature output path must be absolute");
      std::ofstream file(path, std::ios::binary | std::ios::trunc);
      test_require(bool(file), "open feature output");
      file.write(reinterpret_cast<const char*>(actual.data()), static_cast<std::streamsize>(actual.size() * sizeof(float)));
      test_require(bool(file), "write feature output");
      file.close();
      test_require(bool(file), "close feature output");
    }
  }
  const auto comparison = test_value(asr::compare_features(actual, expected));
  std::fprintf(stderr, "feature bit differences=%zu/%zu max_abs=%.9g mean_abs=%.9g\n",
               comparison.bit_differences, actual.size(), comparison.max_abs, comparison.mean_abs);
  if (comparison.bit_differences) {
    if (const char* path = std::getenv("ZERO_ASR_FEATURE_DUMP")) {
      std::vector<float> p(size_t(frames) * 201);
      test_ok(ctx.copy(p.data(), power.mapped(), p.size() * sizeof(float)));
      const auto write = [&](std::string suffix, std::span<const float> data) {
        std::ofstream file(std::string(path) + suffix, std::ios::binary);
        file.write(reinterpret_cast<const char*>(data.data()), static_cast<std::streamsize>(data.size_bytes()));
        test_require(bool(file), "write feature diagnostic");
      };
      write(".power.f32", p);
      write(".mel.f32", actual);
      auto partial = test_value(ZeBatch::create(ctx, 3));
      const uint32_t mel_count = frames * 128;
      test_ok(partial.add("asr_stft_power", kernels.power, {1, frames, 1}, {256, 1, 1},
                          {wave, hann, twiddles, power, ZeArg::u32(n), ZeArg::u32(frames)}));
      test_ok(partial.add("asr_mel_validate", kernels.validate, {1 + (frames - 1) / 64, 1, 1}, {64, 1, 1},
                          {power, flags, ZeArg::u32(frames)}));
      test_ok(partial.add("asr_mel_log_sparse", kernels.mel, {1 + (frames - 1) / 8, 128, 1}, {8, 1, 1},
                          {power, filters, ranges, taps, flags, output, ZeArg::u32(frames)}));
      test_ok(partial.prepare());
      test_ok(partial.run());
      std::vector<float> unscaled(mel_count);
      test_ok(ctx.copy(unscaled.data(), output.mapped(), unscaled.size() * sizeof(float)));
      write(".pre.f32", unscaled);
    }
  }
  const bool silence = std::ranges::all_of(samples, [](float value) { return value == 0.f; });
  test_require(!silence || comparison.bit_differences == 0, "silence features match exactly");
  test_require(comparison.within_limits, "features exceed provisional reference bounds");
}
}
int main(int argc, char** argv) {
  using namespace zero;
  test_require(argc == 2, "usage: asr_features_test KERNEL_DIR");
  auto ctx = test_value(ZeContext::create(false));
  const std::string dir(argv[1]);
  auto a = test_value(ZeModule::load(*ctx, dir + "/asr_stft_power.bin"));
  auto b = test_value(ZeModule::load(*ctx, dir + "/asr_mel_log_sparse.bin"));
  auto v = test_value(ZeModule::load(*ctx, dir + "/asr_mel_validate.bin"));
  auto c = test_value(ZeModule::load(*ctx, dir + "/asr_mel_max_vec4.bin"));
  auto d = test_value(ZeModule::load(*ctx, dir + "/asr_mel_scale.bin"));
  auto ka = test_value(a.kernel("asr_stft_power")), kb = test_value(b.kernel("asr_mel_log_sparse"));
  auto kv = test_value(v.kernel("asr_mel_validate"));
  auto kc = test_value(c.kernel("asr_mel_max_vec4")), kd = test_value(d.kernel("asr_mel_scale"));
  for (const auto* kernel : {&ka, &kv, &kb, &kc, &kd})
    test_require(kernel->info().spill_bytes == 0 && kernel->info().private_bytes == 0, "feature kernel spills");
  const auto hann = asr::hann_window();
  const auto filters = asr::mel_filters();
  const auto compact = test_value(asr::sparse_mel_filters(filters));
  const auto twiddles = asr::feature_twiddles();
  for (size_t j = 0; j < 400; ++j) for (size_t bin = 0; bin < 201; ++bin) {
    const double phase = -2.0 * std::numbers::pi_v<double> * double(bin * j) / 400.0;
    test_require(std::bit_cast<uint32_t>(twiddles[(j * 201 + bin) * 2]) == std::bit_cast<uint32_t>(float(std::cos(phase))) &&
                 std::bit_cast<uint32_t>(twiddles[(j * 201 + bin) * 2 + 1]) == std::bit_cast<uint32_t>(float(std::sin(phase))),
                 "frame-major twiddle bits");
  }
  auto dh = test_value(ZeBuffer::create(*ctx, hann.size() * 4, ZeMemory::device_unfilled));
  auto df = test_value(ZeBuffer::create(*ctx, filters.size() * 4, ZeMemory::device_unfilled));
  auto dt = test_value(ZeBuffer::create(*ctx, twiddles.size() * 4, ZeMemory::device_unfilled));
  auto dr = test_value(ZeBuffer::create(*ctx, compact.ranges.size() * 4, ZeMemory::device_unfilled));
  auto da = test_value(ZeBuffer::create(*ctx, compact.taps.size() * 4, ZeMemory::device_unfilled));
  test_ok(ctx->copy(dh.mapped(), hann.data(), dh.size()));
  test_ok(ctx->copy(df.mapped(), filters.data(), df.size()));
  test_ok(ctx->copy(dt.mapped(), twiddles.data(), dt.size()));
  test_ok(ctx->copy(dr.mapped(), compact.ranges.data(), dr.size()));
  test_ok(ctx->copy(da.mapped(), compact.taps.data(), da.size()));
  const asr::FeatureKernels kernels{ka, kv, kb, kc, kd};
  const char* output = std::getenv("ZERO_ASR_FEATURE_OUTPUT");
  if (output) test_require(std::getenv("ZERO_ASR_FEATURE_REFERENCE_DIR") && std::getenv("ZERO_ASR_FEATURE_ONLY"),
                           "feature output requires one selected reference fixture");
  for (size_t n : {size_t(319), size_t(320), size_t(321)})
    check(*ctx, kernels, dh, df, dt, dr, da, std::vector<float>(n), std::vector<float>((n / 160) * 128, -1.5f));
  if (const char* path = std::getenv("ZERO_ASR_FEATURE_REFERENCE_DIR")) {
    bool matched = false;
    for (const auto* name : {"silence", "impulse_1599", "impulse_1600", "impulse_1601", "tone", "speech"}) {
      if (const char* only = std::getenv("ZERO_ASR_FEATURE_ONLY"))
        if (std::string_view(only) != name) continue;
      matched = true;
      const auto root = std::string(path) + "/" + name;
      check(*ctx, kernels, dh, df, dt, dr, da, read_floats(root + ".pcm.f32"), read_floats(root + ".mel.f32"), true);
    }
    test_require(matched, "selected feature fixture exists");
  }
}

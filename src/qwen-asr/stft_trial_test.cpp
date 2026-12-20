#include "core/test_support.hpp"
#include "qwen-asr/feature_constants.hpp"
#include "qwen-asr/features.hpp"
#include "qwen-asr/mel_sparse.hpp"
#include "ze/module.hpp"

#include <bit>
#include <cmath>
#include <cstdio>
#include <fstream>
#include <numbers>

namespace {
using namespace zero;
void check(ZeContext& ctx, const ZeKernel& baseline, const ZeKernel& candidate,
           const asr::FeatureKernels& other, const ZeBuffer& hann, const ZeBuffer& filters,
           const ZeBuffer& twiddles, const ZeBuffer& trial_twiddles, const ZeBuffer& ranges, const ZeBuffer& taps,
           std::span<const float> hann_cpu, std::span<const float> twiddles_cpu,
           std::vector<float> input, uint32_t group, bool has_legacy) {
  const auto samples = static_cast<uint32_t>(input.size());
  const uint32_t frames = samples / 160, count = frames * 201, mels = frames * 128;
  auto wave = test_value(ZeBuffer::create(ctx, input.size() * 4, ZeMemory::device_unfilled));
  auto power = test_value(ZeBuffer::create(ctx, (size_t(count) + 32) * 4, ZeMemory::device_unfilled));
  auto mel = test_value(ZeBuffer::create(ctx, size_t(mels) * 4, ZeMemory::device_unfilled));
  auto flags = test_value(ZeBuffer::create(ctx, size_t(frames) * 4, ZeMemory::device_unfilled));
  auto maximum = test_value(ZeBuffer::create(ctx, 4, ZeMemory::device_unfilled));
  auto make_batch = [&](bool trial) {
    auto batch = test_value(ZeBatch::create(ctx, 5));
    const bool modern = trial || !has_legacy;
    const std::array<uint32_t, 3> groups = modern ? std::array<uint32_t, 3>{1, frames, 1} : std::array<uint32_t, 3>{1 + (count - 1) / 64, 1, 1};
    const std::array<uint32_t, 3> local = modern ? std::array<uint32_t, 3>{group, 1, 1} : std::array<uint32_t, 3>{64, 1, 1};
    test_ok(batch.add("stft", trial ? candidate : baseline, groups, local,
                      {wave, hann, modern ? trial_twiddles : twiddles, power, ZeArg::u32(samples), ZeArg::u32(frames)}));
    test_ok(batch.add("validate", other.validate, {1 + (frames - 1) / 64, 1, 1}, {64, 1, 1},
                      {power, flags, ZeArg::u32(frames)}));
    test_ok(batch.add("mel", other.mel, {1 + (frames - 1) / 8, 128, 1}, {8, 1, 1},
                      {power, filters, ranges, taps, flags, mel, ZeArg::u32(frames)}));
    test_ok(batch.add("max", other.maximum, {1, 1, 1}, {256, 1, 1}, {mel, maximum, ZeArg::u32(mels)}));
    test_ok(batch.add("scale", other.scale, {1 + (mels - 1) / 64, 1, 1}, {64, 1, 1},
                      {mel, maximum, ZeArg::u32(mels)}));
    test_ok(batch.prepare());
    return batch;
  };
  auto base = make_batch(false), trial = make_batch(true);
  std::vector<uint32_t> poison(size_t(count) + 32, 0x7fa12345), ref(poison.size()), got(poison.size());
  std::vector<uint32_t> expected(mels), actual(mels);
  for (int replay = 0; replay < 2; ++replay) {
    if (replay) for (auto& x : input) x = x * -0.5f + 0.125f;
    test_ok(ctx.copy(wave.mapped(), input.data(), input.size() * 4));
    test_ok(ctx.copy(power.mapped(), poison.data(), poison.size() * 4));
    test_ok(base.run());
    test_ok(ctx.copy(ref.data(), power.mapped(), ref.size() * 4));
    test_ok(ctx.copy(expected.data(), mel.mapped(), expected.size() * 4));
    for (uint32_t frame = 0; frame < frames; ++frame) for (uint32_t bin = 0; bin < 201; ++bin) {
      float real = 0.f, imag = 0.f;
      for (uint32_t j = 0; j < 400; ++j) {
        int64_t source = int64_t(frame) * 160 + j - 200;
        if (source < 0) source = -source;
        if (source >= samples) source = 2 * (int64_t(samples) - 1) - source;
        const float sample = input[size_t(source)] * hann_cpu[j];
        const size_t index = (size_t(bin) * 400 + j) * 2;
        real += sample * twiddles_cpu[index];
        imag += sample * twiddles_cpu[index + 1];
      }
      const float value = real * real + imag * imag;
      if (ref[size_t(frame) * 201 + bin] != std::bit_cast<uint32_t>(value)) {
        std::fprintf(stderr, "CPU STFT oracle mismatch samples=%u replay=%d frame=%u bin=%u\n", samples, replay, frame, bin);
        test_require(false, "baseline raw power matches CPU oracle");
      }
    }
    test_ok(ctx.copy(power.mapped(), poison.data(), poison.size() * 4));
    test_ok(trial.run());
    test_ok(ctx.copy(got.data(), power.mapped(), got.size() * 4));
    test_ok(ctx.copy(actual.data(), mel.mapped(), actual.size() * 4));
    if (got != ref || actual != expected) std::fprintf(stderr, "STFT mismatch samples=%u replay=%d\n", samples, replay);
    test_require(got == ref, "raw power matches baseline including guards");
    test_require(actual == expected, "final features match baseline bitwise");
    for (size_t i = count; i < ref.size(); ++i) test_require(ref[i] == poison[i], "power guard unchanged");
  }
}
}
int main(int argc, char** argv) {
  using namespace zero;
  test_require(argc == 7, "usage: stft_trial_test KERNEL_DIR BASELINE_BIN|- CANDIDATE_BIN GROUP_SIZE SPEECH_PCM_F32|- bin|frame");
  auto n = parse_number<uint32_t>(argv[4], "group");
  test_require(bool(n) && (*n == 208 || *n == 256), "candidate group size");
  auto ctx = test_value(ZeContext::create(false));
  const std::string dir(argv[1]);
  const bool has_legacy = std::string_view(argv[2]) != "-";
  auto base = test_value(ZeModule::load(*ctx, has_legacy ? argv[2] : argv[3]));
  auto cand = test_value(ZeModule::load(*ctx, argv[3]));
  auto valid = test_value(ZeModule::load(*ctx, dir + "/asr_mel_validate.bin"));
  auto mel = test_value(ZeModule::load(*ctx, dir + "/asr_mel_log_sparse.bin"));
  auto max = test_value(ZeModule::load(*ctx, dir + "/asr_mel_max_vec4.bin"));
  auto scale = test_value(ZeModule::load(*ctx, dir + "/asr_mel_scale.bin"));
  auto b = test_value(base.kernel("asr_stft_power")), c = test_value(cand.kernel("asr_stft_power"));
  auto v = test_value(valid.kernel("asr_mel_validate")), m = test_value(mel.kernel("asr_mel_log_sparse"));
  auto x = test_value(max.kernel("asr_mel_max_vec4")), s = test_value(scale.kernel("asr_mel_scale"));
  test_require(c.info().spill_bytes == 0 && c.info().private_bytes == 0, "candidate has no spills or scratch");
  auto h = asr::hann_window(); auto f = asr::mel_filters();
  std::vector<float> t(201 * 400 * 2);
  for (size_t bin = 0; bin < 201; ++bin) for (size_t j = 0; j < 400; ++j) {
    const double phase = -2.0 * std::numbers::pi_v<double> * double(bin * j) / 400.0;
    t[(bin * 400 + j) * 2] = float(std::cos(phase));
    t[(bin * 400 + j) * 2 + 1] = float(std::sin(phase));
  }
  auto tt = t;
  if (std::string_view(argv[6]) == "frame") tt = asr::feature_twiddles();
  else test_require(std::string_view(argv[6]) == "bin", "twiddle layout");
  auto compact = test_value(asr::sparse_mel_filters(f));
  auto upload = [&](const auto& data) {
    auto buffer = test_value(ZeBuffer::create(*ctx, data.size() * 4, ZeMemory::device_unfilled));
    test_ok(ctx->copy(buffer.mapped(), data.data(), data.size() * 4));
    return buffer;
  };
  auto dh = upload(h), df = upload(f), dt = upload(t), dtt = upload(tt), dr = upload(compact.ranges), da = upload(compact.taps);
  const asr::FeatureKernels others{b, v, m, x, s};
  for (size_t length : {201u, 319u, 320u, 321u, 359u, 360u, 479u, 480u, 481u, 1599u, 1600u, 1601u}) {
    for (int kind = 0; kind < 4; ++kind) {
      std::vector<float> wave(length, 0.f);
      if (kind == 1) wave.front() = 1.f;
      if (kind == 2) wave.back() = -1.f;
      if (kind == 3) for (size_t i = 0; i < length; ++i)
        wave[i] = std::sin(float(i) * (2.f * std::numbers::pi_v<float> / 37.f));
      check(*ctx, b, c, others, dh, df, dt, dtt, dr, da, h, t, std::move(wave), *n, has_legacy);
    }
  }
  if (std::string_view(argv[5]) != "-") {
    std::ifstream file(argv[5], std::ios::binary | std::ios::ate);
    test_require(bool(file), "open speech fixture");
    {
      const auto bytes = file.tellg();
      test_require(bytes > 0 && bytes % 4 == 0, "speech fixture length");
      std::vector<float> wave(size_t(bytes) / 4);
      file.seekg(0); file.read(reinterpret_cast<char*>(wave.data()), bytes);
      test_require(bool(file), "speech fixture read");
      check(*ctx, b, c, others, dh, df, dt, dtt, dr, da, h, t, std::move(wave), *n, has_legacy);
    }
  }
}

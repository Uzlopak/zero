#include "qwen-asr/feature_constants.hpp"
#include "qwen-asr/mel_sparse.hpp"
#include "qwen-asr/mel_test_oracle.hpp"
#include "core/test_support.hpp"
#include "ze/batch.hpp"
#include "ze/module.hpp"

#include <algorithm>
#include <array>
#include <bit>
#include <cstdlib>
#include <fstream>

namespace {
using namespace zero;
constexpr uint32_t kLogFloor = 0xc1200000u, kGuard = 0x7fc12345u;
// Sparse differences from the frozen dense GPU baseline: one impulse per
// bin, and named edge patterns. Values remain exact FP32 bit patterns.
struct ImpulseEntry { uint16_t index; uint32_t bits; };
constexpr ImpulseEntry kImpulse[] = {
#include "qwen-asr/mel_impulse_expected.inc"
};
struct PatternEntry { uint8_t scenario, channel; uint32_t bits; };
constexpr PatternEntry kPatterns[] = {
#include "qwen-asr/mel_pattern_expected.inc"
};
struct Kernels { const ZeKernel &log, &validate, &maximum, &scale; };

std::vector<uint32_t> patterns() {
  std::vector<uint32_t> result(16 * 201);
  for (size_t s = 0; s < 16; ++s) for (size_t bin = 0; bin < 201; ++bin) {
    uint32_t x = 0x3f800000u;
    if (s == 0) x = 0;
    if (s == 1) x = 0x3e800000u;
    if (s == 3) x = 1;
    if (s == 4) x = std::bit_cast<uint32_t>(1.e-10f);
    if (s == 5) x = 0x7f7fffffu;
    if (s == 12) x = 0x7f800000u;
    if (s == 13) x = 0x7fc12345u;
    if (s == 14) x = bin % 2 ? 0x80000000u : 0;
    if (s == 15) x = bin % 2 ? 0x7f800000u : 0;
    if (bin == 100) {
      if (s == 6) x = 0x7f800000u;
      if (s == 7) x = 0x7fc12345u;
      if (s == 8) x = 0x7f812345u;
      if (s == 9) x = 0xbf800000u;
      if (s == 10) x = 0x80000000u;
      if (s == 11) x = 0xffc12345u;
    }
    result[s * 201 + bin] = x;
  }
  return result;
}
std::vector<uint32_t> pattern_expected() {
  std::vector<uint32_t> result(16 * 128, kLogFloor);
  for (const auto& entry : kPatterns)
    if (entry.scenario == 1 || entry.scenario == 2 || entry.scenario == 5)
      result[size_t(entry.channel) * 16 + entry.scenario] = entry.bits;
  for (size_t channel = 0; channel < 128; ++channel)
    result[channel * 16 + 9] = result[channel * 16 + 10] = result[channel * 16 + 2];
  for (const auto& entry : kPatterns)
    if (entry.scenario != 1 && entry.scenario != 2 && entry.scenario != 5)
      result[size_t(entry.channel) * 16 + entry.scenario] = entry.bits;
  return result;
}
void check(ZeContext& ctx, const Kernels& k, std::span<const uint32_t> power,
           std::span<const uint32_t> expected, uint32_t frames) {
  const auto filters = asr::mel_filters();
  const auto compact = test_value(asr::sparse_mel_filters(filters));
  auto p = test_value(ZeBuffer::create(ctx, power.size_bytes(), ZeMemory::device_unfilled));
  auto f = test_value(ZeBuffer::create(ctx, filters.size() * 4, ZeMemory::device_unfilled));
  auto r = test_value(ZeBuffer::create(ctx, compact.ranges.size() * 4, ZeMemory::device_unfilled));
  auto t = test_value(ZeBuffer::create(ctx, compact.taps.size() * 4, ZeMemory::device_unfilled));
  auto flags = test_value(ZeBuffer::create(ctx, (size_t(frames) + 1) * 4, ZeMemory::device_unfilled));
  auto out = test_value(ZeBuffer::create(ctx, (size_t(frames) * 128 + 1) * 4, ZeMemory::device_unfilled));
  auto max = test_value(ZeBuffer::create(ctx, 4, ZeMemory::device_unfilled));
  test_ok(ctx.copy(f.mapped(), filters.data(), filters.size() * 4));
  test_ok(ctx.copy(r.mapped(), compact.ranges.data(), compact.ranges.size() * 4));
  test_ok(ctx.copy(t.mapped(), compact.taps.data(), compact.taps.size() * 4));
  test_ok(ctx.copy(static_cast<uint8_t*>(flags.mapped()) + size_t(frames) * 4, &kGuard, 4));
  test_ok(ctx.copy(static_cast<uint8_t*>(out.mapped()) + size_t(frames) * 128 * 4, &kGuard, 4));
  auto batch = test_value(ZeBatch::create(ctx, 2));
  test_ok(batch.add("validate", k.validate, {1 + (frames - 1) / 64, 1, 1}, {64, 1, 1}, {p, flags, ZeArg::u32(frames)}));
  test_ok(batch.add("sparse", k.log, {1 + (frames - 1) / 8, 128, 1}, {8, 1, 1},
                    {p, f, r, t, flags, out, ZeArg::u32(frames)}));
  test_ok(batch.prepare());
  const auto run = [&](std::span<const uint32_t> input, std::span<const uint32_t> want) {
    test_ok(ctx.copy(p.mapped(), input.data(), input.size_bytes()));
    test_ok(batch.run());
    std::vector<uint32_t> actual(want.size() + 1);
    test_ok(ctx.copy(actual.data(), out.mapped(), actual.size() * 4));
    test_require(actual.back() == kGuard && std::equal(want.begin(), want.end(), actual.begin()),
                 "sparse mel matches frozen dense output bit-for-bit");
    std::vector<uint32_t> safety(size_t(frames) + 1);
    test_ok(ctx.copy(safety.data(), flags.mapped(), flags.size()));
    test_require(safety.back() == kGuard, "finite flag guard");
    for (size_t frame = 0; frame < frames; ++frame) {
      bool safe = true;
      for (size_t bin = 0; bin < 201; ++bin) {
        const auto bits = input[frame * 201 + bin];
        if ((bits & 0x80000000u) || (bits & 0x7f800000u) == 0x7f800000u ||
            std::bit_cast<float>(bits) > 160000.f) safe = false;
      }
      test_require(safety[frame] == uint32_t(safe), "finite flag and replay state");
    }
    const uint32_t count = frames * 128, max_bits = asr::test::max_bits(want);
    auto scaled = test_value(ZeBatch::create(ctx, 2));
    test_ok(scaled.add("max", k.maximum, {1, 1, 1}, {256, 1, 1}, {out, max, ZeArg::u32(count)}));
    test_ok(scaled.add("scale", k.scale, {1 + (count - 1) / 64, 1, 1}, {64, 1, 1}, {out, max, ZeArg::u32(count)}));
    test_ok(scaled.prepare()); test_ok(scaled.run());
    uint32_t got_max{};
    test_ok(ctx.copy(&got_max, max.mapped(), 4));
    test_ok(ctx.copy(actual.data(), out.mapped(), actual.size() * 4));
    test_require(got_max == max_bits && actual.back() == kGuard, "max and scale guards");
    for (size_t i = 0; i < want.size(); ++i)
      test_require(actual[i] == asr::test::scale_bits(want[i], max_bits), "scaled mel matches host oracle");
  };
  run(power, expected);
  std::vector<uint32_t> reversed(power.size()), want(expected.size());
  for (size_t frame = 0; frame < frames; ++frame) {
    std::copy_n(power.begin() + static_cast<ptrdiff_t>((frames - frame - 1) * 201), 201,
                reversed.begin() + static_cast<ptrdiff_t>(frame * 201));
    for (size_t channel = 0; channel < 128; ++channel)
      want[channel * frames + frame] = expected[channel * frames + frames - frame - 1];
  }
  run(reversed, want);
}
}
int main(int argc, char** argv) {
  using namespace zero;
  test_require(argc == 5, "usage: asr_mel_log_test SPARSE_BIN VALIDATE_BIN MAX_BIN SCALE_BIN");
  auto ctx = test_value(ZeContext::create(false));
  auto ml = test_value(ZeModule::load(*ctx, argv[1])), mv = test_value(ZeModule::load(*ctx, argv[2]));
  auto mm = test_value(ZeModule::load(*ctx, argv[3])), ms = test_value(ZeModule::load(*ctx, argv[4]));
  auto l = test_value(ml.kernel("asr_mel_log_sparse")), v = test_value(mv.kernel("asr_mel_validate"));
  auto m = test_value(mm.kernel("asr_mel_max_vec4")), s = test_value(ms.kernel("asr_mel_scale"));
  for (const auto* kernel : {&l, &v, &m, &s})
    test_require(kernel->info().spill_bytes == 0 && kernel->info().private_bytes == 0, "mel kernel spills");
  const Kernels k{l,v,m,s};
  auto invalid = asr::mel_filters();
  test_require(invalid.size() == 201 * 128, "mel filter fixture size");
  test_require(!asr::sparse_mel_filters(std::span(invalid).first(100)), "reject invalid filter shape");
  invalid[0] = std::bit_cast<float>(0x7fc12345u);
  test_require(!asr::sparse_mel_filters(invalid), "reject nonfinite filters");
  std::vector<uint32_t> impulses(201 * 201), impulse_expected(128 * 201, kLogFloor);
  for (size_t i = 0; i < 201; ++i) impulses[i * 201 + i] = 0x3f800000u;
  for (const auto& item : kImpulse) impulse_expected[item.index] = item.bits;
  check(*ctx, k, impulses, impulse_expected, 201);
  const auto source = patterns(), golden = pattern_expected();
  for (uint32_t frames : {1u, 2u, 7u, 8u, 9u, 63u, 64u, 65u, 245u, 246u, 247u, 3000u, 6000u}) {
    std::vector<uint32_t> power(size_t(frames) * 201), expected(size_t(frames) * 128);
    for (size_t frame = 0; frame < frames; ++frame) {
      std::copy_n(source.begin() + static_cast<ptrdiff_t>((frame % 16) * 201), 201,
                  power.begin() + static_cast<ptrdiff_t>(frame * 201));
      for (size_t channel = 0; channel < 128; ++channel)
        expected[channel * frames + frame] = golden[channel * 16 + frame % 16];
    }
    check(*ctx, k, power, expected, frames);
  }
  for (size_t scenario = 0; scenario < 16; ++scenario) {
    std::array<uint32_t, 128> expected{};
    for (size_t channel = 0; channel < 128; ++channel) expected[channel] = golden[channel * 16 + scenario];
    check(*ctx, k, std::span(source).subspan(scenario * 201, 201), expected, 1);
  }
}

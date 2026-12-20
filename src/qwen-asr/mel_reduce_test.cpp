#include "core/test_support.hpp"
#include "qwen-asr/mel_test_oracle.hpp"
#include "ze/batch.hpp"
#include "ze/module.hpp"

#include <array>
#include <algorithm>
#include <bit>
#include <charconv>
#include <cmath>
#include <cstdlib>
#include <fstream>
#include <limits>
#include <vector>

namespace {
using namespace zero;
struct Output { std::vector<uint32_t> mel; std::array<uint32_t, 2> maximum{}; };
Output reference(const std::vector<uint32_t>& input, bool replay) {
  constexpr uint32_t guard = 0x7fc12345u;
  std::vector<uint32_t> values = input;
  if (replay) std::reverse(values.begin(), values.end());
  const uint32_t maximum = asr::test::max_bits(values);
  for (auto& bits : values) bits = asr::test::scale_bits(bits, maximum);
  values.push_back(guard);
  return {std::move(values), {maximum, guard}};
}
Output execute(ZeContext& ctx, const ZeKernel& maximum, const ZeKernel& scale, uint32_t group,
               const std::vector<uint32_t>& input, bool replay) {
  const uint32_t count = static_cast<uint32_t>(input.size());
  constexpr uint32_t guard = 0x7fc12345u;
  auto mel = test_value(ZeBuffer::create(ctx, (input.size() + 1) * 4, ZeMemory::device_unfilled));
  auto max = test_value(ZeBuffer::create(ctx, 8, ZeMemory::device_unfilled));
  test_ok(ctx.copy(mel.mapped(), input.data(), input.size() * 4));
  test_ok(ctx.copy(static_cast<uint8_t*>(mel.mapped()) + input.size() * 4, &guard, 4));
  test_ok(ctx.copy(static_cast<uint8_t*>(max.mapped()) + 4, &guard, 4));
  auto batch = test_value(ZeBatch::create(ctx, 2));
  test_ok(batch.add("asr_mel_max", maximum, {1, 1, 1}, {group, 1, 1}, {mel, max, ZeArg::u32(count)}));
  test_ok(batch.add("asr_mel_scale", scale, {1 + (count - 1) / 64, 1, 1}, {64, 1, 1},
                    {mel, max, ZeArg::u32(count)}));
  test_ok(batch.prepare());
  test_ok(batch.run());
  if (replay) {
    std::vector<uint32_t> changed(input.rbegin(), input.rend());
    test_ok(ctx.copy(mel.mapped(), changed.data(), changed.size() * 4));
    test_ok(batch.run());
  }
  Output result{std::vector<uint32_t>(input.size() + 1), {}};
  test_ok(ctx.copy(result.mel.data(), mel.mapped(), result.mel.size() * 4));
  test_ok(ctx.copy(result.maximum.data(), max.mapped(), 8));
  test_require(result.mel.back() == guard && result.maximum[1] == guard, "reduction output guards");
  return result;
}
}

int main(int argc, char** argv) {
  using namespace zero;
  test_require(argc == 3, "usage: asr_mel_reduce_test MAX_VEC4_BIN SCALE_BIN");
  constexpr uint32_t group = 256;
  auto ctx = test_value(ZeContext::create(false));
  auto trial_module = test_value(ZeModule::load(*ctx, argv[1]));
  auto scale_module = test_value(ZeModule::load(*ctx, argv[2]));
  auto trial = test_value(trial_module.kernel("asr_mel_max_vec4"));
  auto scale = test_value(scale_module.kernel("asr_mel_scale"));
  test_require(trial.info().spill_bytes == 0 && trial.info().private_bytes == 0, "candidate spills");
  for (uint32_t count : {1u, 3u, 4u, 5u, 7u, 8u, 9u, 63u, 64u, 65u, 127u, 128u, 129u,
                          255u, 256u, 257u, 1023u, 1024u, 1025u, 384000u, 768000u}) {
    for (unsigned scenario = 0; scenario < 18; ++scenario) {
      std::vector<uint32_t> input(count);
      for (uint32_t i = 0; i < count; ++i)
        input[i] = std::bit_cast<uint32_t>(-float((i * 17u) % 97u + 1u));
      const auto set = [&](size_t i, uint32_t bits) { input[i] = bits; };
      if (scenario <= 2) set(scenario == 0 ? 0 : scenario == 1 ? count / 2 : count - 1, 0x41200000u);
      if (scenario == 3) { set(0, 0x80000000u); set(count - 1, 0x00000000u); }
      if (scenario == 4) { set(0, 0x00000000u); set(count - 1, 0x80000000u); }
      if (scenario == 5) { set(0, 0x7fc12345u); set(count - 1, 0x7fc54321u); }
      if (scenario == 6) { set(count / 2, 0x7f800000u); set(count - 1, 0xff800000u); }
      if (scenario == 7) { set(0, 0x41200000u); set(count - 1, 0x41200000u); }
      if (scenario == 8) std::fill(input.begin(), input.end(), 0x7fc12345u);
      if (scenario == 9) std::fill(input.begin(), input.end(), 0xff800000u);
      if (scenario == 10) std::fill(input.begin(), input.end(), 0x80000000u);
      if (scenario == 11) std::fill(input.begin(), input.end(), 0x00000000u);
      if (scenario == 12) for (size_t i = 0; i < input.size(); ++i) input[i] = i % 2 ? 0x80000000u : 0u;
      if (scenario == 13) for (size_t i = 0; i < input.size(); ++i) input[i] = i % 2 ? 0x7fc12345u : 0xff800000u;
      if (scenario == 14) std::fill(input.begin(), input.end(), 0x7f812345u);
      if (scenario == 15) { set(0, 0xffc12345u); set(count / 2, 0x7f812345u); }
      if (scenario == 16) { set(0, 0xff800000u); set(count / 2, 0x7f800000u); set(count - 1, 0x7fc12345u); }
      if (scenario == 17) { set(0, 0x80000000u); set(count / 2, 0u); set(count - 1, 0x80000000u); }
      for (bool replay : {false, true}) {
        const auto control = reference(input, replay);
        const auto candidate = execute(*ctx, trial, scale, group, input, replay);
        test_require(control.maximum == candidate.maximum && control.mel == candidate.mel,
                     "reduction and scaled values match the independent host oracle bit-for-bit");
      }
    }
  }
  if (const char* path = std::getenv("ZERO_ASR_PRE_SCALE_MEL")) {
    std::ifstream file(path, std::ios::binary | std::ios::ate);
    test_require(bool(file), "open captured pre-scale mel input");
    const auto bytes = file.tellg();
    test_require(bytes > 0 && bytes % 4 == 0, "captured pre-scale mel size");
    std::vector<uint32_t> input(size_t(bytes) / 4);
    file.seekg(0);
    file.read(reinterpret_cast<char*>(input.data()), bytes);
    test_require(bool(file), "read captured pre-scale mel input");
    for (bool replay : {false, true}) {
      const auto control = reference(input, replay);
      const auto candidate = execute(*ctx, trial, scale, group, input, replay);
      test_require(control.maximum == candidate.maximum && control.mel == candidate.mel,
                   "captured mel reduction matches the host oracle bit-for-bit");
    }
  }
}

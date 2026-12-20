#include "core/status.hpp"
#include "ze/batch.hpp"
#include "ze/module.hpp"

#include <chrono>
#include <cstdio>
#include <fstream>

namespace {
using namespace zero;
using Clock = std::chrono::steady_clock;
[[nodiscard]] Status measure(ZeContext& ctx, const ZeKernel& base, const ZeKernel& candidate,
    const ZeKernel& scale, uint32_t candidate_group, std::span<const uint32_t> seed, uint32_t count,
    std::string_view variant, std::string_view scope, bool profile) {
  std::vector<uint32_t> input(count);
  for (size_t i = 0; i < input.size(); ++i) input[i] = seed[i % seed.size()];
  ZERO_ASSIGN(a, ZeBuffer::create(ctx, input.size() * 4, ZeMemory::device_unfilled));
  ZERO_ASSIGN(b, ZeBuffer::create(ctx, input.size() * 4, ZeMemory::device_unfilled));
  ZERO_ASSIGN(ma, ZeBuffer::create(ctx, 4, ZeMemory::device_unfilled));
  ZERO_ASSIGN(mb, ZeBuffer::create(ctx, 4, ZeMemory::device_unfilled));
  ZERO_CHECK(ctx.copy(a.mapped(), input.data(), input.size() * 4));
  ZERO_CHECK(ctx.copy(b.mapped(), input.data(), input.size() * 4));
  ZERO_ASSIGN(ba, ZeBatch::create(ctx, 2));
  ZERO_ASSIGN(bb, ZeBatch::create(ctx, 2));
  ZERO_CHECK(ba.add("mel_max", base, {1, 1, 1}, {8, 1, 1}, {a, ma, ZeArg::u32(count)}));
  ZERO_CHECK(bb.add("mel_max", candidate, {1, 1, 1}, {candidate_group, 1, 1}, {b, mb, ZeArg::u32(count)}));
  if (scope != "max") {
    ZERO_CHECK(ba.add("mel_scale", scale, {1 + (count - 1) / 64, 1, 1}, {64, 1, 1}, {a, ma, ZeArg::u32(count)}));
    ZERO_CHECK(bb.add("mel_scale", scale, {1 + (count - 1) / 64, 1, 1}, {64, 1, 1}, {b, mb, ZeArg::u32(count)}));
  }
  ZERO_CHECK(ba.prepare()); ZERO_CHECK(bb.prepare());
  ZERO_CHECK(ba.run()); ZERO_CHECK(bb.run());
  uint32_t max_a{}, max_b{};
  ZERO_CHECK(ctx.copy(&max_a, ma.mapped(), 4));
  ZERO_CHECK(ctx.copy(&max_b, mb.mapped(), 4));
  if (max_a != max_b) return failure("mel benchmark maximum differs bitwise", ErrorCode::validation);
  if (scope != "max") {
    std::vector<uint32_t> expected(count), actual(count);
    ZERO_CHECK(ctx.copy(expected.data(), a.mapped(), expected.size() * 4));
    ZERO_CHECK(ctx.copy(actual.data(), b.mapped(), actual.size() * 4));
    if (expected != actual) return failure("mel benchmark scaled output differs bitwise", ErrorCode::validation);
  }
  for (int warm = 0; warm < 2; ++warm) { ZERO_CHECK(ba.run()); ZERO_CHECK(bb.run()); }
  for (int round = 0; round < 8; ++round) {
    const bool reverse = round % 2 != 0;
    for (int position = 0; position < 4; ++position) {
      const bool trial = (position == 1 || position == 2) != reverse;
      ZeBuffer& buffer = trial ? b : a;
      ZeBatch& batch = trial ? bb : ba;
      if (scope == "max_scale") ZERO_CHECK(ctx.copy(buffer.mapped(), input.data(), input.size() * 4));
      const auto begin = Clock::now();
      if (scope == "copy_max_scale") ZERO_CHECK(ctx.copy(buffer.mapped(), input.data(), input.size() * 4));
      ZERO_CHECK(batch.run(profile));
      const double us = std::chrono::duration<double, std::micro>(Clock::now() - begin).count();
      double gpu_us = 0;
      if (profile) {
        ZERO_ASSIGN(timing, batch.timings());
        gpu_us = timing.total_ms * 1000;
      }
      std::printf("{\"candidate\":\"%.*s\",\"group\":%u,\"count\":%u,\"scope\":\"%.*s\","
                  "\"round\":%d,\"position\":%d,\"arm\":\"%s\",\"us\":%.6f,"
                  "\"profiled\":%s,\"gpu_us\":%.6f}\n",
                  int(variant.size()), variant.data(), candidate_group, count, int(scope.size()), scope.data(),
                  round, position, trial ? "trial" : "baseline", us, profile ? "true" : "false", gpu_us);
    }
  }
  return {};
}
}
int main(int argc, char** argv) {
  using namespace zero;
  if ((argc != 7 && argc != 8) || (argc == 8 && std::string_view(argv[7]) != "--profile")) {
    std::fprintf(stderr, "usage: asr_mel_reduce BASE_BIN CAND_BIN SCALE_BIN CAND_NAME GROUP CAPTURE [--profile]\n"); return 2;
  }
  auto group = parse_number<uint32_t>(argv[5], "group");
  if (!group || (*group != 64 && *group != 128 && *group != 256)) return 2;
  std::ifstream file(argv[6], std::ios::binary | std::ios::ate);
  if (!file) return 2;
  const auto bytes = file.tellg();
  if (bytes <= 0 || bytes % 4) return 2;
  std::vector<uint32_t> seed(size_t(bytes) / 4);
  file.seekg(0); file.read(reinterpret_cast<char*>(seed.data()), bytes);
  if (!file) return 2;
  auto ctx = ZeContext::create(argc == 8);
  if (!ctx) { std::fprintf(stderr, "%s\n", ctx.error().message.c_str()); return 1; }
  auto a = ZeModule::load(**ctx, argv[1]), b = ZeModule::load(**ctx, argv[2]), s = ZeModule::load(**ctx, argv[3]);
  if (!a || !b || !s) return 1;
  auto base = a->kernel("asr_mel_max"), candidate = b->kernel(argv[4]), scale = s->kernel("asr_mel_scale");
  if (!base || !candidate || !scale) return 1;
  for (uint32_t count : {12800u, 31488u, 384000u, 768000u})
    for (const auto scope : {"max", "max_scale", "copy_max_scale"}) {
      auto status = measure(**ctx, *base, *candidate, *scale, *group, seed, count, argv[4], scope, argc == 8);
      if (!status) { std::fprintf(stderr, "%s\n", status.error().message.c_str()); return 1; }
    }
}

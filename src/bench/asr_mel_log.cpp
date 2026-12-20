#include "core/status.hpp"
#include "qwen-asr/feature_constants.hpp"
#include "qwen-asr/mel_sparse.hpp"
#include "ze/batch.hpp"
#include "ze/module.hpp"

#include <chrono>
#include <cstdio>
#include <fstream>

namespace {
using namespace zero;
using Clock = std::chrono::steady_clock;
struct Kernels { const ZeKernel &base, &candidate, &validate, &maximum, &scale; bool sparse, two_frames, partial, channels; };
[[nodiscard]] Status measure(ZeContext& ctx, const Kernels& k, std::span<const uint32_t> seed,
                             uint32_t frames, std::string_view scope, bool profile) {
  std::vector<uint32_t> input(size_t(frames) * 201);
  for (size_t i = 0; i < input.size(); ++i) input[i] = seed[i % seed.size()];
  const auto filters = asr::mel_filters();
  ZERO_ASSIGN(compact, asr::sparse_mel_filters(filters));
  ZERO_ASSIGN(a, ZeBuffer::create(ctx, input.size() * 4, ZeMemory::device_unfilled));
  ZERO_ASSIGN(b, ZeBuffer::create(ctx, input.size() * 4, ZeMemory::device_unfilled));
  ZERO_ASSIGN(f, ZeBuffer::create(ctx, filters.size() * 4, ZeMemory::device_unfilled));
  ZERO_ASSIGN(r, ZeBuffer::create(ctx, compact.ranges.size() * 4, ZeMemory::device_unfilled));
  ZERO_ASSIGN(t, ZeBuffer::create(ctx, compact.taps.size() * 4, ZeMemory::device_unfilled));
  ZERO_ASSIGN(flags, ZeBuffer::create(ctx, size_t(frames) * 4, ZeMemory::device_unfilled));
  const uint32_t partial_count = (1 + (frames - 1) / 8) * 128;
  ZERO_ASSIGN(partial, ZeBuffer::create(ctx, size_t(partial_count) * 4, ZeMemory::device_unfilled));
  ZERO_ASSIGN(oa, ZeBuffer::create(ctx, size_t(frames) * 128 * 4, ZeMemory::device_unfilled));
  ZERO_ASSIGN(ob, ZeBuffer::create(ctx, size_t(frames) * 128 * 4, ZeMemory::device_unfilled));
  ZERO_ASSIGN(ma, ZeBuffer::create(ctx, 4, ZeMemory::device_unfilled));
  ZERO_ASSIGN(mb, ZeBuffer::create(ctx, 4, ZeMemory::device_unfilled));
  ZERO_CHECK(ctx.copy(a.mapped(), input.data(), input.size() * 4));
  ZERO_CHECK(ctx.copy(b.mapped(), input.data(), input.size() * 4));
  ZERO_CHECK(ctx.copy(f.mapped(), filters.data(), filters.size() * 4));
  ZERO_CHECK(ctx.copy(r.mapped(), compact.ranges.data(), compact.ranges.size() * 4));
  ZERO_CHECK(ctx.copy(t.mapped(), compact.taps.data(), compact.taps.size() * 4));
  ZERO_ASSIGN(ba, ZeBatch::create(ctx, 4)); ZERO_ASSIGN(bb, ZeBatch::create(ctx, 4));
  const uint32_t count = frames * 128;
  if (k.partial) {
    ZERO_CHECK(ba.add("validate", k.validate, {1 + (frames - 1) / 64, 1, 1}, {64, 1, 1},
                      {a, flags, ZeArg::u32(frames)}));
    ZERO_CHECK(ba.add("mel_sparse", k.base, {1 + (frames - 1) / 8, 128, 1}, {8, 1, 1},
                      {a, f, r, t, flags, oa, ZeArg::u32(frames)}));
  } else {
    ZERO_CHECK(ba.add("mel_log", k.base, {1 + (count - 1) / 64, 1, 1}, {64, 1, 1},
                      {a, f, oa, ZeArg::u32(frames)}));
  }
  if (k.sparse) {
    ZERO_CHECK(bb.add("validate", k.validate, {1 + (frames - 1) / 64, 1, 1}, {64, 1, 1},
                      {b, flags, ZeArg::u32(frames)}));
    if (k.partial)
      ZERO_CHECK(bb.add("mel_partial", k.candidate, {1 + (frames - 1) / 8, 128, 1}, {8, 1, 1},
                        {b, f, r, t, flags, ob, partial, ZeArg::u32(frames)}));
    else
      ZERO_CHECK(bb.add("mel_sparse", k.candidate, {1 + (frames - 1) / 8, 128, 1}, {8, 1, 1},
                        {b, f, r, t, flags, ob, ZeArg::u32(frames)}));
  } else {
    const uint32_t per_group = k.two_frames ? 16 : 8;
    const std::array<uint32_t, 3> grid = k.channels ? std::array<uint32_t, 3>{16, frames, 1} :
                                                      std::array<uint32_t, 3>{1 + (frames - 1) / per_group, 128, 1};
    ZERO_CHECK(bb.add("mel_2d", k.candidate, grid, {8, 1, 1},
                      {b, f, ob, ZeArg::u32(frames)}));
  }
  if (scope != "log") {
    ZERO_CHECK(ba.add("max", k.maximum, {1, 1, 1}, {256, 1, 1}, {oa, ma, ZeArg::u32(count)}));
    ZERO_CHECK(bb.add("max", k.maximum, {1, 1, 1}, {256, 1, 1},
                      {k.partial ? partial : ob, mb, ZeArg::u32(k.partial ? partial_count : count)}));
    ZERO_CHECK(ba.add("scale", k.scale, {1 + (count - 1) / 64, 1, 1}, {64, 1, 1},
                      {oa, ma, ZeArg::u32(count)}));
    ZERO_CHECK(bb.add("scale", k.scale, {1 + (count - 1) / 64, 1, 1}, {64, 1, 1},
                      {ob, mb, ZeArg::u32(count)}));
  }
  ZERO_CHECK(ba.prepare()); ZERO_CHECK(bb.prepare());
  ZERO_CHECK(ba.run()); ZERO_CHECK(bb.run());
  std::vector<uint32_t> expected(count), actual(count);
  ZERO_CHECK(ctx.copy(expected.data(), oa.mapped(), oa.size()));
  ZERO_CHECK(ctx.copy(actual.data(), ob.mapped(), ob.size()));
  if (expected != actual) return failure("mel benchmark outputs differ bitwise", ErrorCode::validation);
  for (int round = 0; round < 8; ++round) {
    for (int position = 0; position < 4; ++position) {
      const bool trial = (position == 1 || position == 2) != (round % 2 != 0);
      auto& batch = trial ? bb : ba;
      auto& buffer = trial ? b : a;
      const auto begin = Clock::now();
      if (scope == "copy_log_max_scale") ZERO_CHECK(ctx.copy(buffer.mapped(), input.data(), input.size() * 4));
      ZERO_CHECK(batch.run(profile));
      const double us = std::chrono::duration<double, std::micro>(Clock::now() - begin).count();
      double gpu_us = 0;
      if (profile) { ZERO_ASSIGN(times, batch.timings()); gpu_us = times.total_ms * 1000; }
      std::printf("{\"variant\":\"%s\",\"frames\":%u,\"scope\":\"%.*s\","
                  "\"round\":%d,\"position\":%d,\"arm\":\"%s\",\"us\":%.6f,"
                  "\"profiled\":%s,\"gpu_us\":%.6f,\"power_bytes\":%zu,\"flag_bytes\":%zu,"
                  "\"compact_bytes\":%zu,\"partial_bytes\":%zu}\n", k.partial ? "partial" : k.sparse ? "sparse" : k.two_frames ? "2frame" : k.channels ? "channel" : "2d", frames, int(scope.size()),
                  scope.data(), round, position, trial ? "trial" : "baseline", us,
                  profile ? "true" : "false", gpu_us, input.size() * 4, k.sparse ? flags.size() : 0,
                  k.sparse ? r.size() + t.size() : 0, k.partial ? partial.size() : 0);
    }
  }
  return {};
}
}
int main(int argc, char** argv) {
  using namespace zero;
  if ((argc != 8 && argc != 9) || (std::string_view(argv[6]) != "2d" && std::string_view(argv[6]) != "channel" && std::string_view(argv[6]) != "2frame" && std::string_view(argv[6]) != "sparse" && std::string_view(argv[6]) != "partial") ||
      (argc == 9 && std::string_view(argv[8]) != "--profile")) {
    std::fprintf(stderr, "usage: asr_mel_log BASE TRIAL VALIDATE MAX SCALE 2d|channel|2frame|sparse|partial CAPTURE [--profile]\n"); return 2;
  }
  std::ifstream file(argv[7], std::ios::binary | std::ios::ate);
  if (!file) return 2;
  const auto bytes = file.tellg();
  if (bytes <= 0 || bytes % 4) return 2;
  std::vector<uint32_t> seed(size_t(bytes) / 4);
  file.seekg(0); file.read(reinterpret_cast<char*>(seed.data()), bytes);
  if (!file) return 2;
  auto ctx = ZeContext::create(argc == 9); if (!ctx) return 1;
  auto a = ZeModule::load(**ctx, argv[1]), b = ZeModule::load(**ctx, argv[2]);
  auto v = ZeModule::load(**ctx, argv[3]), m = ZeModule::load(**ctx, argv[4]), s = ZeModule::load(**ctx, argv[5]);
  if (!a || !b || !v || !m || !s) return 1;
  const bool partial = std::string_view(argv[6]) == "partial";
  const bool sparse = partial || std::string_view(argv[6]) == "sparse";
  const bool two_frames = std::string_view(argv[6]) == "2frame";
  const bool channels = std::string_view(argv[6]) == "channel";
  auto base = a->kernel(partial ? "asr_mel_log_sparse" : "asr_mel_log");
  auto candidate = b->kernel(partial ? "asr_mel_log_sparse_partial" : sparse ? "asr_mel_log_sparse" : two_frames ? "asr_mel_log_2frame" : channels ? "asr_mel_log_channel" : "asr_mel_log_2d");
  auto validate = v->kernel("asr_mel_validate"), maximum = m->kernel("asr_mel_max_vec4"), scale = s->kernel("asr_mel_scale");
  if (!base || !candidate || !validate || !maximum || !scale) return 1;
  const Kernels k{*base,*candidate,*validate,*maximum,*scale,sparse,two_frames,partial,channels};
  for (uint32_t frames : {100u, 246u, 3000u, 6000u})
    for (const auto scope : {"log", "log_max_scale", "copy_log_max_scale"}) {
      auto status = measure(**ctx, k, seed, frames, scope, argc == 9);
      if (!status) { std::fprintf(stderr, "%s\n", status.error().message.c_str()); return 1; }
    }
}

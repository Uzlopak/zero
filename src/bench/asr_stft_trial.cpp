#include "core/status.hpp"
#include "qwen-asr/feature_constants.hpp"
#include "qwen-asr/features.hpp"
#include "ze/batch.hpp"
#include "ze/module.hpp"
#include <chrono>
#include <cstdio>
#include <fstream>
#include <cmath>
#include <numbers>
using namespace zero;
using Clock = std::chrono::steady_clock;
[[nodiscard]] Status run(const std::string& basepath, const std::string& trialpath,
                         std::span<const float> seed, uint32_t samples, uint32_t group, bool profile, bool transposed) {
  ZERO_ASSIGN(ctx, ZeContext::create(profile));
  ZERO_ASSIGN(bm, ZeModule::load(*ctx, basepath)); ZERO_ASSIGN(tm, ZeModule::load(*ctx, trialpath));
  ZERO_ASSIGN(base, bm.kernel("asr_stft_power")); ZERO_ASSIGN(trial, tm.kernel("asr_stft_power"));
  std::vector<float> wave(samples);
  for (size_t i = 0; i < wave.size(); ++i) wave[i] = seed[i % seed.size()];
  auto hann = asr::hann_window();
  std::vector<float> twiddles(201 * 400 * 2);
  for (size_t bin = 0; bin < 201; ++bin) for (size_t j = 0; j < 400; ++j) {
    const double phase = -2.0 * std::numbers::pi_v<double> * double(bin * j) / 400.0;
    twiddles[(bin * 400 + j) * 2] = float(std::cos(phase));
    twiddles[(bin * 400 + j) * 2 + 1] = float(std::sin(phase));
  }
  auto tt = transposed ? asr::feature_twiddles() : twiddles;
  const uint32_t frames = samples / 160, count = frames * 201;
  ZERO_ASSIGN(w, ZeBuffer::create(*ctx, size_t(samples) * 4, ZeMemory::device_unfilled));
  ZERO_ASSIGN(h, ZeBuffer::create(*ctx, hann.size() * 4, ZeMemory::device_unfilled));
  ZERO_ASSIGN(t, ZeBuffer::create(*ctx, twiddles.size() * 4, ZeMemory::device_unfilled));
  ZERO_ASSIGN(tc, ZeBuffer::create(*ctx, tt.size() * 4, ZeMemory::device_unfilled));
  ZERO_ASSIGN(a, ZeBuffer::create(*ctx, size_t(count) * 4, ZeMemory::device_unfilled));
  ZERO_ASSIGN(b, ZeBuffer::create(*ctx, size_t(count) * 4, ZeMemory::device_unfilled));
  ZERO_CHECK(ctx->copy(w.mapped(), wave.data(), w.size()));
  ZERO_CHECK(ctx->copy(h.mapped(), hann.data(), h.size()));
  ZERO_CHECK(ctx->copy(t.mapped(), twiddles.data(), t.size()));
  ZERO_CHECK(ctx->copy(tc.mapped(), tt.data(), tc.size()));
  ZERO_ASSIGN(ba, ZeBatch::create(*ctx, 1)); ZERO_ASSIGN(bb, ZeBatch::create(*ctx, 1));
  ZERO_CHECK(ba.add("base", base, {1 + (count - 1) / 64, 1, 1}, {64, 1, 1},
                    {w,h,t,a,ZeArg::u32(samples),ZeArg::u32(frames)}));
  ZERO_CHECK(bb.add("trial", trial, {1,frames,1}, {group,1,1},
                    {w,h,tc,b,ZeArg::u32(samples),ZeArg::u32(frames)}));
  ZERO_CHECK(ba.prepare()); ZERO_CHECK(bb.prepare());
  ZERO_CHECK(ba.run()); ZERO_CHECK(bb.run());
  std::vector<uint32_t> x(count), y(count);
  ZERO_CHECK(ctx->copy(x.data(), a.mapped(), a.size())); ZERO_CHECK(ctx->copy(y.data(), b.mapped(), b.size()));
  if (x != y) return failure("STFT output differs bitwise", ErrorCode::validation);
  for (int round = 0; round < 8; ++round) for (int pos = 0; pos < 4; ++pos) {
    const bool is_trial = (pos == 1 || pos == 2) != (round % 2 != 0);
    auto& batch = is_trial ? bb : ba;
    const auto start = Clock::now(); ZERO_CHECK(batch.run(profile));
    const double us = std::chrono::duration<double, std::micro>(Clock::now() - start).count();
    double gpu = 0; if (profile) { ZERO_ASSIGN(times, batch.timings()); gpu = times.total_ms * 1000; }
    std::printf("{\"samples\":%u,\"frames\":%u,\"round\":%d,\"position\":%d,\"arm\":\"%s\",\"us\":%.6f,\"gpu_us\":%.6f,\"profiled\":%s}\n",
                samples, frames, round, pos, is_trial ? "trial" : "baseline", us, gpu, profile ? "true" : "false");
  }
  return {};
}
int main(int argc, char** argv) {
  if (argc != 6 && argc != 7) { std::fprintf(stderr, "usage: asr_stft_trial BASE TRIAL GROUP SPEECH_F32 bin|frame [--profile]\n"); return 2; }
  auto group = parse_number<uint32_t>(argv[3], "group");
  if (!group || (*group != 208 && *group != 256) || (std::string_view(argv[5]) != "bin" && std::string_view(argv[5]) != "frame") || (argc == 7 && std::string_view(argv[6]) != "--profile")) return 2;
  std::ifstream file(argv[4], std::ios::binary | std::ios::ate); if (!file) return 2;
  auto bytes = file.tellg(); if (bytes <= 0 || bytes % 4) return 2;
  std::vector<float> seed(size_t(bytes) / 4); file.seekg(0);
  file.read(reinterpret_cast<char*>(seed.data()), bytes); if (!file) return 2;
  for (uint32_t samples : {16000u,39381u,480000u,960000u}) {
    auto status = run(argv[1], argv[2], seed, samples, *group, argc == 7, std::string_view(argv[5]) == "frame");
    if (!status) { std::fprintf(stderr, "%s\n", status.error().message.c_str()); return 1; }
  }
}

// Alternate dense versus tiled selection or serial versus paired steps on fixed encoder rows.
#include "qwen-asr/decoder.hpp"
#include "format/safetensors.hpp"
#include "ze/kernels.hpp"
#include <chrono>
#include <map>
#include <optional>
#include <cstdio>
#include <fstream>
namespace {
using namespace zero;
using namespace zero::asr;
using Clock = std::chrono::steady_clock;

struct Arm {
  DecoderState state;
  ZeBuffer audio;
  ZeBatch prefill, step;
};
[[nodiscard]] Result<Arm> prepare(ZeContext& ctx, const Decoder& decoder, const Prompt& prompt, uint32_t rows,
                                  DecoderMode mode) {
  ZERO_ASSIGN(s, DecoderState::create(ctx, prompt, rows, 2, 65536, mode));
  ZERO_ASSIGN(audio, s.audio_view());
  ZERO_ASSIGN(b, ZeBatch::create(ctx, decoder.prefill_dispatches(s)));
  ZERO_CHECK(decoder.record_prefill(b, s));
  ZERO_CHECK(b.prepare());
  ZERO_ASSIGN(step, ZeBatch::create(ctx, Decoder::next_dispatches));
  ZERO_CHECK(decoder.record_next(step, s, 1));
  ZERO_CHECK(step.prepare());
  return Arm{std::move(s), std::move(audio), std::move(b), std::move(step)};
}
[[nodiscard]] Status compare_pair(ZeContext& ctx, const Decoder& decoder, const Prompt& prompt,
                                  std::span<const uint16_t> audio, uint32_t runs, bool profile) {
  const auto rows = uint32_t(audio.size() / 1024);
  ZERO_ASSIGN(a, prepare(ctx, decoder, prompt, rows, DecoderMode::tiled));
  ZERO_ASSIGN(other, decoder_prompt(rows > 1 ? rows - 1 : rows));
  ZERO_ASSIGN(b, prepare(ctx, decoder, other, rows > 1 ? rows - 1 : rows, DecoderMode::tiled));
  for (auto* arm : {&a, &b}) {
    ZERO_CHECK(ctx.copy(arm->audio.mapped(), audio.data(), arm->audio.size()));
    ZERO_CHECK(arm->prefill.run());
  }
  ZERO_ASSIGN(both, ZeBatch::create(ctx, Decoder::pair_dispatches));
  ZERO_CHECK(decoder.record_pair(both, a.state, 1, b.state, 1));
  ZERO_CHECK(both.prepare());
  std::optional<std::pair<uint32_t, uint32_t>> reference;
  for (uint32_t n = 0; n <= runs; ++n) {
    for (uint32_t j = 0; j < 2; ++j) {
      const bool paired = (n + j) % 2;
      auto start = Clock::now();
      if (paired) {
        ZERO_CHECK(both.run(profile));
      } else {
        ZERO_CHECK(a.step.run(profile));
        ZERO_CHECK(b.step.run(profile));
      }
      double wall = std::chrono::duration<double, std::milli>(Clock::now() - start).count();
      ZERO_ASSIGN(x, a.state.token(ctx, 1));
      ZERO_ASSIGN(y, b.state.token(ctx, 1));
      if (reference && *reference != std::pair{x, y}) return failure("paired generation changed token IDs");
      reference = std::pair{x, y};
      if (!n) continue;
      std::printf("{\"paired\":%s,\"run\":%u,\"step_ms\":%.6f", paired ? "true" : "false", n, wall);
      if (profile) {
        std::map<std::string, double> totals;
        for (auto* batch : {paired ? &both : &a.step, paired ? nullptr : &b.step}) {
          if (!batch) continue;
          ZERO_ASSIGN(times, batch->timings());
          for (size_t t = 0; t < batch->size(); ++t) totals[batch->name(t)] += times.dispatch_ms[t];
        }
        for (const auto& [name, ms] : totals) std::printf(",\"%s\":%.6f", name.c_str(), ms);
      }
      std::puts("}");
    }
  }
  return {};
}
[[nodiscard]] Status run(const char* model, const char* path, uint32_t runs, std::string_view mode) {
  std::ifstream f(path, std::ios::binary | std::ios::ate);
  auto bytes = f.tellg();
  if (!f || bytes <= 0 || bytes > 65536 * 2048 || bytes % 2048) return failure("invalid encoder rows");
  std::vector<uint16_t> audio(size_t(bytes) / 2);
  if (!f.seekg(0).read(reinterpret_cast<char*>(audio.data()), bytes)) return failure("read encoder rows");
  const auto rows = uint32_t(audio.size() / 1024);
  ZERO_ASSIGN(prompt, decoder_prompt(rows));
  ZERO_ASSIGN(ctx, ZeContext::create(mode == "--profile-pair"));
  ZERO_ASSIGN(file, SafeTensorsFile::open(model));
  ZERO_ASSIGN(decoder, Decoder::load(*ctx, ze_kernel_directory(), file, true));
  if (!mode.empty()) return compare_pair(*ctx, decoder, prompt, audio, runs, mode == "--profile-pair");
  ZERO_ASSIGN(dense, prepare(*ctx, decoder, prompt, rows, DecoderMode::logits));
  ZERO_ASSIGN(tiled, prepare(*ctx, decoder, prompt, rows, DecoderMode::tiled));
  for (uint32_t n = 0; n <= runs; ++n) {
    uint32_t previous = 0, next = 0;
    for (uint32_t j = 0; j < 2; ++j) {
      bool tile = (n + j) % 2;
      auto& a = tile ? tiled : dense;
      ZERO_CHECK(ctx->copy(a.audio.mapped(), audio.data(), a.audio.size()));
      auto start = Clock::now();
      ZERO_CHECK(a.prefill.run());
      ZERO_ASSIGN(first, a.state.token(*ctx, 0));
      auto mid = Clock::now();
      ZERO_CHECK(a.step.run());
      ZERO_ASSIGN(second, a.state.token(*ctx, 1));
      auto end = Clock::now();
      if (j && (previous != first || next != second)) return failure("greedy IDs differ between modes");
      previous = first;
      next = second;
      if (n)
        std::printf("{\"tiled\":%s,\"run\":%u,\"positions\":%u,\"prefill_ms\":%.6f,\"step_ms\":%.6f,"
                    "\"first\":%u,\"second\":%u,\"output_bytes\":%zu,\"kv_bytes\":%zu}\n",
                    tile ? "true" : "false", n, a.state.prompt_rows(),
                    std::chrono::duration<double, std::milli>(mid - start).count(),
                    std::chrono::duration<double, std::milli>(end - mid).count(), first, second,
                    a.state.output().size(), a.state.kv_bytes());
    }
  }
  return {};
}
} // namespace
int main(int argc, char** argv) {
  const std::string_view mode = argc == 5 ? argv[4] : "";
  if (argc != 4 && mode != "--pair" && mode != "--profile-pair") {
    std::fprintf(stderr, "usage: asr_generation_bench MODEL.safetensors ROWS.bf16 RUNS [--pair|--profile-pair]\n");
    return 2;
  }
  auto n = zero::parse_number<uint32_t>(argv[3], "runs");
  if (!n || !*n || *n == UINT32_MAX) return 2;
  auto status = run(argv[1], argv[2], *n, mode);
  if (!status) std::fprintf(stderr, "%s\n", status.error().message.c_str());
  return status ? 0 : 1;
}

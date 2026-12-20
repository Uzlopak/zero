// Alternate full-vocabulary and per-tile selection on identical projected input.
#include "qwen-asr/decoder.hpp"
#include "format/safetensors.hpp"
#include "ze/kernels.hpp"
#include <chrono>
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
[[nodiscard]] Status run(const char* model, const char* path, uint32_t runs) {
  std::ifstream f(path, std::ios::binary | std::ios::ate);
  auto bytes = f.tellg();
  if (!f || bytes <= 0 || bytes > 65536 * 2048 || bytes % 2048) return failure("invalid encoder rows");
  std::vector<uint16_t> audio(size_t(bytes) / 2);
  if (!f.seekg(0).read(reinterpret_cast<char*>(audio.data()), bytes)) return failure("read encoder rows");
  const auto rows = uint32_t(audio.size() / 1024);
  ZERO_ASSIGN(prompt, decoder_prompt(rows));
  ZERO_ASSIGN(ctx, ZeContext::create(false));
  ZERO_ASSIGN(file, SafeTensorsFile::open(model));
  ZERO_ASSIGN(decoder, Decoder::load(*ctx, ze_kernel_directory(), file, true));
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
  if (argc != 4) {
    std::fprintf(stderr, "usage: asr_generation_bench MODEL.safetensors ROWS.bf16 RUNS\n");
    return 2;
  }
  auto n = zero::parse_number<uint32_t>(argv[3], "runs");
  if (!n || !*n || *n == UINT32_MAX) return 2;
  auto status = run(argv[1], argv[2], *n);
  if (!status) std::fprintf(stderr, "%s\n", status.error().message.c_str());
  return status ? 0 : 1;
}

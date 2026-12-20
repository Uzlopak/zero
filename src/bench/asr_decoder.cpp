// Device-resident projected input through first decoder block and one cached step.
#include "qwen-asr/decoder.hpp"
#include "format/safetensors.hpp"
#include "ze/kernels.hpp"
#include <chrono>
#include <cstdio>
#include <fstream>

namespace {
using namespace zero;
[[nodiscard]] Status run(const char* model, const char* path, uint32_t runs) {
  std::ifstream f(path, std::ios::binary | std::ios::ate);
  const auto bytes = f.tellg();
  if (!f || bytes <= 0 || bytes > 65536 * 2048 || bytes % 2048) return failure("invalid projected BF16 rows");
  std::vector<uint16_t> audio(size_t(bytes) / 2);
  if (!f.seekg(0).read(reinterpret_cast<char*>(audio.data()), bytes)) return failure("short audio rows");
  uint32_t rows = uint32_t(audio.size() / 1024);
  ZERO_ASSIGN(prompt, asr::decoder_prompt(rows));
  ZERO_ASSIGN(ctx, ZeContext::create(false));
  ZERO_ASSIGN(file, SafeTensorsFile::open(model));
  ZERO_ASSIGN(decoder, asr::Decoder::load(*ctx, ze_kernel_directory(), file));
  ZERO_ASSIGN(state, asr::DecoderState::create(*ctx, prompt, rows, 1, 65536));
  ZERO_ASSIGN(direct, state.audio_view());
  ZERO_ASSIGN(copy, ZeBuffer::create(*ctx, direct.size(), ZeMemory::device_unfilled));
  const auto prepare = [&](const ZeBuffer* src) -> Result<ZeBatch> {
    ZERO_ASSIGN(batch, ZeBatch::create(*ctx, decoder.prefill_dispatches(state)));
    ZERO_CHECK(decoder.record_prefill(batch, state, src));
    ZERO_CHECK(batch.prepare());
    return batch;
  };
  ZERO_ASSIGN(placed, prepare(nullptr));
  ZERO_ASSIGN(copied, prepare(&copy));
  ZERO_ASSIGN(step, ZeBatch::create(*ctx, asr::Decoder::step_dispatches));
  ZERO_CHECK(decoder.record_step(step, state, 9707));
  ZERO_CHECK(step.prepare());
  using Clock = std::chrono::steady_clock;
  for (uint32_t i = 0; i < runs + 1; ++i) {
    for (uint32_t j = 0; j < 2; ++j) {
      bool extra = (i + j) % 2;
      // Restore the producer's output before the timer in both arms.
      ZERO_CHECK(ctx->copy((extra ? copy : direct).mapped(), audio.data(), direct.size()));
      auto begin = Clock::now();
      ZERO_CHECK((extra ? copied : placed).run());
      auto end = Clock::now();
      ZERO_CHECK(step.run());
      auto done = Clock::now();
      if (i)
        std::printf("{\"rows\":%u,\"run\":%u,\"copy\":%s,\"prefill_ms\":%.6f,\"step_ms\":%.6f,"
                    "\"kv_bytes\":%zu,\"scratch_bytes\":%zu}\n",
                    rows, i, extra ? "true" : "false",
                    std::chrono::duration<double, std::milli>(end - begin).count(),
                    std::chrono::duration<double, std::milli>(done - end).count(), state.kv_bytes(),
                    state.scratch_bytes());
    }
  }
  return {};
}
} // namespace
int main(int argc, char** argv) {
  if (argc != 4) {
    std::fprintf(stderr, "usage: asr_decoder_bench MODEL.safetensors ROWS.bf16 RUNS\n");
    return 2;
  }
  auto n = zero::parse_number<uint32_t>(argv[3], "runs");
  if (!n || !*n || *n == UINT32_MAX) return 2;
  auto result = run(argv[1], argv[2], *n);
  if (!result) std::fprintf(stderr, "%s\n", result.error().message.c_str());
  return result ? 0 : 1;
}

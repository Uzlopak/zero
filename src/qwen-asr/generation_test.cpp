#include "qwen-asr/decoder.hpp"
#include "core/test_support.hpp"
#include "format/safetensors.hpp"
#include "ze/kernels.hpp"
#include <cstdio>
#include <cstdlib>
#include <fstream>
namespace {
using namespace zero;
using namespace zero::asr;
template <class T> std::vector<T> load(const std::string& path, size_t count) {
  std::ifstream in(path, std::ios::binary | std::ios::ate);
  test_require(in && in.tellg() == std::streamoff(count * sizeof(T)), "bad generation capture");
  std::vector<T> data(count);
  test_require(bool(in.seekg(0).read(reinterpret_cast<char*>(data.data()), std::streamsize(count * sizeof(T)))),
               "read capture");
  return data;
}
void check(ZeContext& ctx, const std::string& path, const ZeBuffer& buffer, size_t first, size_t count) {
  auto wanted = load<uint16_t>(path, count);
  std::vector<uint16_t> got(count);
  test_ok(ctx.copy(got.data(), buffer.data<uint16_t>() + first, count * 2));
  size_t errors = 0;
  for (size_t i = 0; i < count; ++i)
    if (got[i] != wanted[i] && errors++ < 3)
      std::fprintf(stderr, "%s at %zu: got %04x expected %04x\n", path.c_str(), i, got[i], wanted[i]);
  if (errors) std::fprintf(stderr, "%zu mismatches in %zu\n", errors, count);
  test_require(!errors, "bit-exact generation");
}
void compare(ZeContext& ctx, const Decoder& decoder, const std::string& dir, uint32_t frames, DecoderMode mode) {
  const std::string base = dir + "/" + std::to_string(frames);
  auto rows = test_value(encoder_rows(frames));
  auto prompt = test_value(decoder_prompt(rows));
  auto state = test_value(DecoderState::create(ctx, prompt, rows, 5, 65536, mode));
  auto view = test_value(state.audio_view());
  auto audio = load<uint16_t>(base + ".tower.bf16", rows * 1024);
  auto tokens = load<uint32_t>(base + ".tokens", 5);
  test_ok(ctx.copy(view.mapped(), audio.data(), view.size()));
  test_require(state.kv_bytes() == (state.prompt_rows() + 5) * 4096ull * 28, "full KV budget");
  for (uint32_t i = 0; i < 5; ++i) {
    const auto n = state.prompt_rows();
    if (!i && mode == DecoderMode::tiled) {
      auto invalid = test_value(ZeBatch::create(ctx, 1));
      test_require(!decoder.record_range(invalid, state, n, 1) && !decoder.record_range(invalid, state, 1, 0),
                   "invalid prefill range");
      for (uint32_t start = 0; start < n; start += 100) {
        auto part = test_value(ZeBatch::create(ctx, Decoder::next_dispatches));
        test_ok(decoder.record_range(part, state, start, std::min(100u, n - start)));
        test_ok(part.prepare());
        test_ok(part.run());
      }
      check(ctx, base + ".0.hidden.bf16", state.hidden(), 0, n * 1024);
      test_require(test_value(state.token(ctx, 0)) == tokens[0], "split prefill selects the same ID");
      test_ok(ctx.copy(view.mapped(), audio.data(), view.size()));
    }
    auto count = i ? Decoder::next_dispatches : decoder.prefill_dispatches(state);
    auto batch = test_value(ZeBatch::create(ctx, count));
    test_require(!decoder.record_next(batch, state, 0) && !decoder.record_next(batch, state, 5),
                 "invalid feedback position");
    if (i)
      test_ok(decoder.record_next(batch, state, i));
    else
      test_ok(decoder.record_prefill(batch, state));
    test_require(batch.size() == count, "dispatch count");
    test_ok(batch.prepare());
    test_ok(batch.run());
    auto prefix = base + "." + std::to_string(i);
    check(ctx, prefix + ".hidden.bf16", state.hidden(), i ? (n + i - 1) * 1024 : 0, i ? 1024 : n * 1024);
    if (mode == DecoderMode::logits)
      check(ctx, prefix + ".logits.bf16", state.output(), 0, 151936);
    else
      test_require(state.output().size() < 151936 * 2, "no dense logits");
    auto token = test_value(state.token(ctx, i));
    std::fprintf(stderr, "%u/%u got %u expected %u\n", frames, i, token, tokens[i]);
    test_require(token == tokens[i], "GPU greedy selection");
  }
}
void silu_midpoint(ZeContext& ctx) {
  auto kernel = test_value(Qwen4ZeKernel::load(ctx, ze_kernel_directory(), "asr_decoder_silu"));
  auto src = test_value(ZeBuffer::create(ctx, 6144 * 2));
  auto dst = test_value(ZeBuffer::create(ctx, 3072 * 2));
  std::fill_n(src.data<uint16_t>(), 3072, uint16_t(0x40be));
  std::fill_n(src.data<uint16_t>() + 3072, 3072, uint16_t(0x3f80));
  auto b = test_value(ZeBatch::create(ctx, 1));
  test_ok(b.add("asr_decoder_silu", kernel.kernel, {6, 1, 1}, {128, 1, 1}, {src, dst}));
  test_ok(b.prepare());
  test_ok(b.run());
  for (uint32_t i = 0; i < 3072; ++i) test_require(dst.data<uint16_t>()[i] == 0x40bd, "BF16 SiLU midpoint");
}
void ties(ZeContext& ctx) {
  auto kernel = test_value(Qwen4ZeKernel::load(ctx, ze_kernel_directory(), "asr_decoder_argmax"));
  auto src = test_value(ZeBuffer::create(ctx, 151936 * 2, ZeMemory::device_unfilled));
  auto dst = test_value(ZeBuffer::create(ctx, 8, ZeMemory::device));
  std::vector<uint16_t> logits(151936, 0xc000);
  logits[151704] = logits[257] = logits[511] = 0xbf80;
  test_ok(ctx.copy(src.mapped(), logits.data(), src.size()));
  auto b = test_value(ZeBatch::create(ctx, 1));
  test_ok(b.add("asr_decoder_argmax", kernel.kernel, {1, 1, 1}, {256, 1, 1},
                {src, dst, ZeArg::u32(0), ZeArg::u32(1)}));
  test_ok(b.prepare());
  test_ok(b.run());
  uint32_t ids[2];
  test_ok(ctx.copy(ids, dst.mapped(), 8));
  test_require(ids[0] == 0 && ids[1] == 257, "negative logits and ties select lowest index");
}
} // namespace
int main() {
  using namespace zero;
  using namespace zero::asr;
  auto ctx = test_value(ZeContext::create(false));
  silu_midpoint(*ctx);
  ties(*ctx);
  const char* model = std::getenv("ZERO_ASR_TEST_MODEL");
  const char* dir = std::getenv("ZERO_ASR_GENERATION_REFERENCE");
  if (model && dir) {
    auto file = test_value(SafeTensorsFile::open(std::string(model) + "/model.safetensors"));
    auto decoder = test_value(Decoder::load(*ctx, ze_kernel_directory(), file, true));
    for (auto mode : {DecoderMode::logits, DecoderMode::tiled})
      for (auto frames : {1u, 100u, 800u, 1100u}) compare(*ctx, decoder, dir, frames, mode);
  }
}

#include "qwen-asr/decoder.hpp"
#include "qwen-asr/encoder.hpp"
#include "core/test_support.hpp"
#include "format/safetensors.hpp"
#include "ze/kernels.hpp"
#include <algorithm>
#include <cstdlib>
#include <fstream>
#include <cstdio>

namespace {
using namespace zero;
using namespace zero::asr;
std::vector<uint16_t> read(const std::string& path, size_t count) {
  std::ifstream f(path, std::ios::binary | std::ios::ate);
  test_require(f && f.tellg() == std::streamoff(count * 2), "decoder capture length");
  std::vector<uint16_t> v(count);
  test_require(bool(f.seekg(0).read(reinterpret_cast<char*>(v.data()), std::streamsize(count * 2))),
               "decoder capture");
  return v;
}

void check(ZeContext& ctx, const ZeBuffer& buffer, const std::string& path, uint32_t rows, uint32_t first = 0) {
  auto expected = read(path + ".bf16", size_t(rows) * 1024);
  auto actual = expected;
  test_ok(ctx.copy(actual.data(), buffer.data<uint16_t>() + first * 1024, actual.size() * 2));
  size_t errors = 0;
  for (size_t i = 0; i < actual.size(); ++i)
    if (actual[i] != expected[i]) {
      if (errors++ < 3)
        std::fprintf(stderr, "%s row=%zu col=%zu got=%04x want=%04x\n", path.c_str(), i / 1024, i % 1024,
                     actual[i], expected[i]);
    }
  test_require(!errors, "exact first decoder block");
}

void attention(ZeContext& ctx, uint32_t first) {
  const auto k = test_value(Qwen4ZeKernel::load(ctx, ze_kernel_directory(), "asr_decoder_attention"));
  constexpr uint32_t rows = 2;
  const uint32_t end = first + rows;
  auto zero = [&](size_t bytes) { return test_value(ZeBuffer::create(ctx, bytes, ZeMemory::device)); };
  auto q = zero(rows * 3072 * 2), keys = zero(end * 2048), values = zero(end * 2048), out = zero(rows * 4096);
  auto scores = zero(rows * 16 * end * 4);
  // Only the last V is nonzero. The earlier query must see zero. With
  // uniform scores, the last output is exactly one or two for each head pair.
  std::vector<uint16_t> last(1024);
  for (size_t h = 0; h < 8; ++h)
    std::fill_n(last.data() + h * 128, 128, uint16_t((end == 2 ? 0x4000 : 0x4480) + (h % 2) * 128));
  test_ok(ctx.copy(values.data<uint16_t>() + (end - 1) * 1024, last.data(), 2048));
  auto batch = test_value(ZeBatch::create(ctx, 1));
  test_require(!record_decoder_attention(batch, k.kernel, q, keys, values, out, scores, first, rows + 1),
               "short KV extent");
  test_require(!record_decoder_attention(batch, k.kernel, q, keys, values, out, scores, UINT32_MAX, rows),
               "position overflow");
  test_ok(record_decoder_attention(batch, k.kernel, q, keys, values, out, scores, first, rows));
  test_ok(batch.prepare());
  test_ok(batch.run());
  std::vector<uint16_t> result(4096);
  test_ok(ctx.copy(result.data(), out.mapped(), out.size()));
  for (size_t i = 0; i < result.size(); ++i)
    test_require(result[i] == (i < 2048 ? 0 : 0x3f80 + ((i / 256) % 2) * 128),
                 "causal cutoff and grouped KV heads");
}

void chain(ZeContext& ctx, const SafeTensorsFile& file, const Decoder& decoder, const std::string& base) {
  auto encoder = test_value(Encoder::load(ctx, ze_kernel_directory(), file, EncoderStage::tower));
  constexpr uint32_t rows = 143;
  auto p = test_value(decoder_prompt(rows));
  auto state = test_value(DecoderState::create(ctx, p, rows, 1, 65536));
  auto audio = test_value(state.audio_view());
  auto src = test_value(ZeBuffer::create(ctx, rows * 1792, ZeMemory::device_unfilled));
  const auto input = read(base + ".rows.bf16", rows * 896);
  test_ok(ctx.copy(src.mapped(), input.data(), src.size()));
  auto batch = test_value(ZeBatch::create(ctx, encoder.dispatches(rows) + decoder.prefill_dispatches(state)));
  test_ok(encoder.record(batch, src, audio, rows));
  test_ok(decoder.record_prefill(batch, state));
  test_ok(batch.prepare());
  test_ok(batch.run());
  check(ctx, state.hidden(), base + ".prefill", state.prompt_rows());
}

void compare(ZeContext& ctx, const Decoder& decoder, const std::string& prefix, uint32_t rows) {
  const auto prompt = test_value(decoder_prompt(rows));
  const uint32_t n = uint32_t(prompt.ids.size());
  auto state = test_value(DecoderState::create(ctx, prompt, rows, 1, n + 1));
  test_require(state.kv_bytes() == (n + 1) * 4096, "right-sized BF16 KV");
  auto direct = test_value(state.audio_view());
  auto separate = test_value(ZeBuffer::create(ctx, direct.size(), ZeMemory::device_unfilled));
  const auto audio = read(prefix + ".tower.bf16", rows * 1024);
  // Cancelling an unsubmitted recording must leave the same state reusable.
  {
    auto cancelled = test_value(ZeBatch::create(ctx, decoder.prefill_dispatches(state)));
    test_ok(decoder.record_prefill(cancelled, state));
    test_ok(cancelled.prepare());
  }
  for (auto chunk : {128u, 13u, 1u}) {
    if (chunk == 1 && rows > 200) continue;
    const auto& src = chunk == 13 ? separate : direct;
    test_ok(ctx.copy(src.mapped(), audio.data(), src.size()));
    auto batch = test_value(ZeBatch::create(ctx, decoder.prefill_dispatches(state, chunk)));
    test_require(!decoder.record_prefill(batch, state, &state.hidden(), chunk), "reject overlap");
    test_require(!decoder.record_prefill(batch, state, nullptr, 0), "reject zero chunk");
    test_require(!decoder.record_step(batch, state, 151705), "reject invalid token");
    test_require(!batch.size(), "invalid requests leave recording empty");
    test_ok(decoder.record_prefill(batch, state, chunk == 13 ? &separate : nullptr, chunk));
    test_ok(batch.prepare());
    test_ok(batch.run());
    check(ctx, state.hidden(), prefix + ".prefill", n);
    auto step = test_value(ZeBatch::create(ctx, Decoder::step_dispatches));
    test_ok(decoder.record_step(step, state, 9707));
    test_ok(step.prepare());
    test_ok(step.run());
    check(ctx, state.keys(), prefix + ".key", n + 1);
    check(ctx, state.values(), prefix + ".value", n + 1);
    check(ctx, state.hidden(), prefix + ".step", 1, n);
    if (chunk == 128) {
      auto changed = audio;
      std::fill(changed.begin(), changed.end(), 0);
      test_ok(ctx.copy(src.mapped(), changed.data(), src.size()));
      test_ok(batch.run());
      test_ok(step.run());
      std::vector<uint16_t> result(n * 1024);
      test_ok(ctx.copy(result.data(), state.hidden().mapped(), result.size() * 2));
      auto original = read(prefix + ".prefill.bf16", n * 1024);
      test_require(std::equal(result.data(), result.data() + prompt.audio_offset * 1024, original.data()) &&
                       result != original,
                   "causal prefix is unaffected by replacement audio");
      test_ok(ctx.copy(src.mapped(), audio.data(), src.size()));
      test_ok(batch.run());
      check(ctx, state.hidden(), prefix + ".prefill", n);
      test_ok(step.run());
      check(ctx, state.hidden(), prefix + ".step", 1, n);
    }
  }
  std::fprintf(stderr, "%u rows exact direct, copy, split and cached decoder\n", rows);
}
} // namespace
int main() {
  using namespace zero;
  using namespace zero::asr;
  auto ctx = test_value(ZeContext::create(false));
  attention(*ctx, 0);
  attention(*ctx, 1022);
  auto p = test_value(decoder_prompt(2));
  test_require(p.ids.size() == 17 && p.audio_offset == 9, "empty-context ASR template");
  test_require(!decoder_prompt(0) && !decoder_prompt(65536), "invalid audio length");
  test_require(!DecoderState::create(*ctx, p, 2, 2, 18) && !DecoderState::create(*ctx, p, 2, 0, 18) &&
                   !DecoderState::create(*ctx, p, 2, 1, 65537),
               "generation budget and capacity");
  auto state = test_value(DecoderState::create(*ctx, p, 2, 1, 65536));
  test_require(state.kv_bytes() == 18 * 4096, "reserve only live prompt plus budget");
  p.ids[9] = 42;
  test_require(!DecoderState::create(*ctx, p, 2, 1, 18), "missing pad");
  p.ids[9] = 151676;
  p.ids[0] = 151676;
  test_require(!DecoderState::create(*ctx, p, 2, 1, 18), "extra pad");
  p.ids[0] = -1;
  test_require(!DecoderState::create(*ctx, p, 2, 1, 18), "negative token");
  const auto* model = std::getenv("ZERO_ASR_TEST_MODEL");
  const auto* ref = std::getenv("ZERO_ASR_STEM_REFERENCE");
  if (model && ref) {
    auto file = test_value(SafeTensorsFile::open(std::string(model) + "/model.safetensors"));
    auto decoder = test_value(Decoder::load(*ctx, ze_kernel_directory(), file));
    for (auto frames : {1u, 100u, 800u, 1100u})
      compare(*ctx, decoder, std::string(ref) + "/" + std::to_string(frames), test_value(encoder_rows(frames)));
    compare(*ctx, decoder, std::string(ref) + "/long", 500);
    chain(*ctx, file, decoder, std::string(ref) + "/1100");
  }
}

#include "qwen-asr/decoder.hpp"
#include "core/test_support.hpp"
#include "format/safetensors.hpp"
#include "ze/kernels.hpp"
#include <cstdlib>

namespace {
using namespace zero;
using namespace zero::asr;

void equal(ZeContext& ctx, const ZeBuffer& a, const ZeBuffer& b, size_t bytes) {
  test_require(bytes <= a.size() && bytes <= b.size(), "comparison bounds");
  std::vector<uint8_t> x(bytes), y(bytes);
  test_ok(ctx.copy(x.data(), a.mapped(), bytes));
  test_ok(ctx.copy(y.data(), b.mapped(), bytes));
  test_require(x == y, "paired decoder must match serial bytes");
}

// Exercise the native paths even on builders without the external model.
void kernels(ZeContext& ctx) {
  const auto load = [&](const char* name) {
    auto kernel = test_value(Qwen4ZeKernel::load(ctx, ze_kernel_directory(), name));
    const auto& info = kernel.kernel.info();
    test_require(!info.spill_bytes && !info.private_bytes && info.subgroup_size == 8, "spill-free SIMD8 pair");
    return kernel;
  };
  const auto buffer = [&](size_t n) { return test_value(ZeBuffer::create(ctx, 2 * n)); };
  auto x = buffer(1024), y = buffer(1024), weights = buffer(1024 * 6144);
  auto a = buffer(6144), b = buffer(6144), sa = buffer(6144), sb = buffer(6144);
  auto hidden = buffer(1024), values = buffer(1024);
  for (size_t i = 0; i < 1024; ++i) {
    x.data<uint16_t>()[i] = uint16_t(0x3e00 + (i * 13) % 512);
    y.data<uint16_t>()[i] = uint16_t(0xbe00 + (i * 27) % 512);
  }
  for (size_t i = 0; i < weights.size() / 2; ++i)
    weights.data<uint16_t>()[i] = uint16_t(0x3a00 + ((i * 17 + i / 19) % 1024) + (i % 3 ? 0x8000 : 0));
  const auto linear = load("asr_decoder_linear"), pair = load("asr_decoder_linear_pair");
  const auto head = load("asr_decoder_head"), heads = load("asr_decoder_head_pair");
  const auto u = ZeArg::u32;
  auto batch = test_value(ZeBatch::create(ctx, 3));
  const auto single = [&](const ZeBuffer& input, const ZeBuffer& out) {
    test_ok(batch.add("gate", linear.kernel, {6144 / 8, 1, 1}, {8, 8, 1},
                      {input, weights, out, hidden, values, u(0), u(1), u(2), u(1)}));
  };
  single(x, sa);
  single(y, sb);
  test_ok(batch.add("gate_pair", pair.kernel, {6144 / 8, 1, 1}, {8, 8, 1},
                    {x, y, weights, a, hidden, values, u(0), b, hidden, values, u(0), u(2)}));
  test_ok(batch.prepare());
  test_ok(batch.run());
  equal(ctx, a, sa, sa.size());
  equal(ctx, b, sb, sb.size());
  for (uint32_t tiled : {0u, 1u}) {
    auto h = test_value(ZeBatch::create(ctx, 3));
    test_ok(h.add("head", head.kernel, {4, 1, 1}, {128, 1, 1}, {x, weights, sa, u(tiled)}));
    test_ok(h.add("head", head.kernel, {4, 1, 1}, {128, 1, 1}, {y, weights, sb, u(tiled)}));
    test_ok(h.add("head_pair", heads.kernel, {4, 1, 1}, {128, 1, 1}, {x, y, weights, a, b, u(tiled)}));
    test_ok(h.prepare());
    test_ok(h.run());
    equal(ctx, a, sa, tiled ? 32 : 128);
    equal(ctx, b, sb, tiled ? 32 : 128);
  }
}
void compare(ZeContext& ctx, const DecoderState& a, const DecoderState& b, uint32_t i) {
  test_require(test_value(a.token(ctx, i)) == test_value(b.token(ctx, i)), "same greedy ID");
  equal(ctx, a.output(), b.output(), a.output().size());
  const size_t bytes = (a.prompt_rows() + i) * 2048;
  equal(ctx, a.hidden(), b.hidden(), bytes);
  for (size_t j = 0; j < a.layers().size(); ++j) {
    equal(ctx, a.layers()[j].keys, b.layers()[j].keys, bytes);
    equal(ctx, a.layers()[j].values, b.layers()[j].values, bytes);
  }
}

void check(ZeContext& ctx, const Decoder& decoder, DecoderMode mode) {
  auto prepare = [&](uint32_t rows, uint32_t budget) {
    auto prompt = test_value(decoder_prompt(rows));
    auto s = test_value(DecoderState::create(ctx, prompt, rows, budget, 65536, mode));
    auto audio = test_value(s.audio_view());
    std::vector<uint16_t> data(rows * 1024);
    for (size_t i = 0; i < data.size(); ++i) data[i] = uint16_t(0x3e00 + (i * 13 + rows) % 512);
    test_ok(ctx.copy(audio.mapped(), data.data(), audio.size()));
    auto batch = test_value(ZeBatch::create(ctx, decoder.prefill_dispatches(s)));
    test_ok(decoder.record_prefill(batch, s));
    test_ok(batch.prepare());
    test_ok(batch.run());
    return s;
  };
  auto a = prepare(3, 5), x = prepare(3, 5), b = prepare(23, 3), y = prepare(23, 3);
  auto single = [&](const DecoderState& s, uint32_t i) {
    auto batch = test_value(ZeBatch::create(ctx, Decoder::next_dispatches));
    test_ok(decoder.record_next(batch, s, i));
    test_ok(batch.prepare());
    test_ok(batch.run());
  };
  single(a, 1);
  single(x, 1);
  for (uint32_t i = 1; i <= 2; ++i) {
    auto batch = test_value(ZeBatch::create(ctx, Decoder::pair_dispatches));
    test_require(!decoder.record_pair(batch, a, 1, a, 2) && !decoder.record_pair(batch, a, 0, b, 1) &&
                 !decoder.record_pair(batch, a, 2, b, 3) && !batch.size(), "reject invalid pair before recording");
    single(x, i + 1);
    single(y, i);
    test_ok(i == 1 ? decoder.record_pair(batch, a, i + 1, b, i) : decoder.record_pair(batch, b, i, a, i + 1));
    test_require(batch.size() == Decoder::pair_dispatches, "paired dispatch count");
    test_ok(batch.prepare());
    test_ok(batch.run());
    compare(ctx, a, x, i + 1);
    compare(ctx, b, y, i);
  }
  single(a, 4);
  single(x, 4);
  compare(ctx, a, x, 4);
}
} // namespace

int main() {
  using namespace zero;
  using namespace zero::asr;
  auto ctx = test_value(ZeContext::create(false));
  kernels(*ctx);
  if (const auto* root = std::getenv("ZERO_ASR_TEST_MODEL")) {
    auto file = test_value(SafeTensorsFile::open(std::string(root) + "/model.safetensors"));
    auto decoder = test_value(Decoder::load(*ctx, ze_kernel_directory(), file, true));
    for (auto mode : {DecoderMode::logits, DecoderMode::tiled}) check(*ctx, decoder, mode);
  }
}

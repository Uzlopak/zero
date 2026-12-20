#include "qwen-asr/encoder_ops.hpp"
#include "qwen-asr/stem_conv1.hpp"
#include "runner/kernel.hpp"
#include "core/test_support.hpp"
#include <algorithm>
#include <cstdio>
#include <cstdlib>
#include <fstream>
#include <string>
#include <vector>
using namespace zero;
namespace {
std::vector<uint16_t> read(const std::string& p, size_t n) {
  std::ifstream f(p, std::ios::binary | std::ios::ate);
  test_require(f && f.tellg() == std::streamoff(n * 2), "fixture size");
  std::vector<uint16_t> v(n);
  test_require(bool(f.seekg(0).read(reinterpret_cast<char*>(v.data()), std::streamsize(n * 2))), "fixture read");
  return v;
}
void run(ZeContext& ctx, const ZeKernel& kernel, uint32_t rows, const char* dir) {
  const size_t n = size_t(rows) * 896;
  std::vector<uint16_t> input(n), residual((rows + 2) * 896), weights(3 * 896 * 896), bias(3 * 896),
      expected(3 * n), out(3 * n + 1792, 0xa5a5);
  if (dir) {
    const std::string base = std::string(dir) + "/", prefix = base + std::to_string(rows) + ".";
    input = read(prefix + "norm.bf16", n);
    for (size_t p = 0; p < 3; ++p) {
      const char* names[] = {"q", "k", "v"};
      auto w = read(base + names[p] + ".weight.bf16", 896 * 896);
      auto b = read(base + names[p] + ".bias.bf16", 896);
      std::copy(b.begin(), b.end(), bias.data() + p * 896);
      for (size_t c = 0; c < 896; ++c)
        for (size_t k = 0; k < 896; ++k) weights[((p * 448 + k / 2) * 896 + c) * 2 + k % 2] = w[c * 896 + k];
      auto e = read(prefix + names[p] + ".bf16", n);
      std::copy(e.begin(), e.end(), expected.data() + p * n);
    }
  } else {
    std::fill(input.begin(), input.end(), 0x3f80);
    if (rows > 104)
      for (size_t r = 0; r < rows; ++r)
        std::fill_n(input.data() + r * 896, 896, r % 2 ? 0x4000 : 0x3f80);
    std::fill(bias.begin(), bias.end(), 0x3f80);
    std::fill(expected.begin(), expected.end(), 0x4000);
    for (size_t p = 0; p < 3; ++p)
      for (size_t c = 0; c < 896; ++c) weights[((p * 448 + c / 2) * 896 + c) * 2 + c % 2] = 0x3f80;
  }
  auto alloc = [&](size_t bytes) { return test_value(ZeBuffer::create(ctx, bytes, ZeMemory::device_unfilled)); };
  auto x = alloc((n + 896) * 2), w = alloc(weights.size() * 2), b = alloc(bias.size() * 2), y = alloc(out.size() * 2);
  test_ok(ctx.copy(x.mapped(), input.data(), input.size() * 2));
  test_ok(ctx.copy(w.mapped(), weights.data(), w.size()));
  test_ok(ctx.copy(b.mapped(), bias.data(), b.size()));
  test_ok(ctx.copy(y.mapped(), out.data(), y.size()));
  if (rows <= 104) {
    auto batch = test_value(ZeBatch::create(ctx, 1));
    test_ok(asr::record_encoder_linear(batch, kernel, x, w, b, nullptr, y, 0, rows));
    test_ok(batch.prepare());
    test_ok(batch.run());
    test_ok(ctx.copy(out.data(), y.mapped(), y.size()));
    size_t errors = 0;
    for (size_t i = 0; i < expected.size(); ++i)
      if (out[i] != expected[i]) {
        if (errors < 3) std::fprintf(stderr, "qkv rows=%u i=%zu got=%04x want=%04x\n", rows, i, out[i], expected[i]);
        ++errors;
      }
    std::fprintf(stderr, "qkv rows=%u mismatches=%zu/%zu\n", rows, errors, expected.size());
    test_require(!errors, "exact qkv");
    test_require(out[expected.size()] == 0xa5a5, "qkv guard");
  }
  if (!dir) {
    std::fill(residual.begin(), residual.end(), 0x3f80);
    std::fill(out.begin(), out.end(), 0xa5a5);
    auto r = alloc(residual.size() * 2);
    test_ok(ctx.copy(r.mapped(), residual.data(), r.size()));
    test_ok(ctx.copy(y.mapped(), out.data(), y.size()));
    auto obatch = test_value(ZeBatch::create(ctx, 1));
    test_ok(asr::record_encoder_linear(obatch, kernel, x, w, b, &r, y, 1, rows));
    test_ok(obatch.prepare());
    test_ok(obatch.run());
    test_ok(ctx.copy(out.data(), y.mapped(), y.size()));
    test_require(out[0] == 0xa5a5 && out[896 + n] == 0xa5a5, "synthetic output guards");
    for (size_t i = 0; i < n; ++i)
      test_require(out[896 + i] == (rows > 104 && (i / 896) % 2 ? 0x4080 : 0x4040),
                   "synthetic residual projection");
    auto bad = test_value(ZeBatch::create(ctx, 1));
    test_require(!asr::record_encoder_linear(bad, kernel, x, w, b, nullptr, y, 0, 0), "zero rows rejected");
    test_require(!asr::record_encoder_linear(bad, kernel, x, w, b, nullptr, y, 1, rows), "qkv offset rejected");
    test_require(!asr::record_encoder_linear(bad, kernel, x, w, b, nullptr, y, 0, 105), "too many rows rejected");
    test_require(!asr::record_encoder_linear(bad, kernel, x, w, b, &r, y, 0, 417), "residual row limit");
    test_require(!asr::record_encoder_linear(bad, kernel, x, w, b, nullptr, x, 0, rows), "alias rejected");
    test_require(!asr::record_encoder_linear(bad, kernel, x, w, b, &r, y, UINT32_MAX, rows),
                 "output extent rejected");
    test_require(bad.size() == 0, "invalid requests record nothing");
    return;
  }
  const std::string base = std::string(dir) + "/", prefix = base + std::to_string(rows) + ".";
  input = read(prefix + "context.bf16", n);
  auto res = read(prefix + "input.bf16", n);
  std::copy(res.begin(), res.end(), residual.begin() + 896);
  auto raw = read(base + "out.weight.bf16", 896 * 896);
  auto ob = read(base + "out.bias.bf16", 896);
  auto result = read(prefix + "result.bf16", n);
  for (size_t c = 0; c < 896; ++c)
    for (size_t k = 0; k < 896; ++k) weights[(k / 2 * 896 + c) * 2 + k % 2] = raw[c * 896 + k];
  std::fill(out.begin(), out.end(), 0xa5a5);
  auto r = alloc(residual.size() * 2);
  test_ok(ctx.copy(x.mapped(), input.data(), input.size() * 2));
  test_ok(ctx.copy(w.mapped(), weights.data(), w.size()));
  test_ok(ctx.copy(b.mapped(), ob.data(), ob.size() * 2));
  test_ok(ctx.copy(r.mapped(), residual.data(), r.size()));
  test_ok(ctx.copy(y.mapped(), out.data(), y.size()));
  auto obatch = test_value(ZeBatch::create(ctx, 1));
  test_ok(asr::record_encoder_linear(obatch, kernel, x, w, b, &r, y, 1, rows));
  test_ok(obatch.prepare());
  test_ok(obatch.run());
  test_ok(ctx.copy(out.data(), y.mapped(), y.size()));
  size_t errors = 0;
  for (size_t i = 0; i < n; ++i)
    if (out[896 + i] != result[i]) {
      if (errors < 3)
        std::fprintf(stderr, "out rows=%u i=%zu got=%04x want=%04x\n", rows, i, out[896 + i], result[i]);
      ++errors;
    }
  std::fprintf(stderr, "out rows=%u mismatches=%zu/%zu\n", rows, errors, n);
  test_require(!errors, "exact output");
  test_require(out[0] == 0xa5a5 && out[896 + n] == 0xa5a5, "output guards");
}
// A single path from input channel 895 through GELU(1) to decoder channel
// 1023 checks both packing strides, the activation and the last output lane.
void project(ZeContext& ctx, const ZeKernel& kernel, uint32_t rows) {
  const auto upload = [&](std::span<const uint16_t> data) {
    auto buf = test_value(ZeBuffer::create(ctx, data.size_bytes(), ZeMemory::device_unfilled));
    test_ok(ctx.copy(buf.mapped(), data.data(), buf.size()));
    return buf;
  };
  std::vector<uint16_t> x((rows + 1) * 896), a(896 * 896), b(896 * 1024), bias(1024),
      result((rows + 1) * 1024 + 16, 0xa5a5);
  for (uint32_t r = 0; r < rows; ++r) x[r * 896 + 895] = r % 2 ? 0 : 0x3f80;
  a.back() = b.back() = 0x3f80;
  bias[0] = 0x3f00;
  auto input = upload(x), w1 = upload(a), w2 = upload(b), out = upload(result), table = upload(asr::stem_gelu());
  auto hidden = upload(x), shift = upload(bias);
  auto zero = upload(std::vector<uint16_t>(896));
  auto batch = test_value(ZeBatch::create(ctx, 2));
  test_require(!asr::record_encoder_projection(batch, kernel, input, w1, zero, nullptr, out, rows),
               "short final weights");
  test_require(!asr::record_encoder_projection(batch, kernel, input, w1, zero, &zero, hidden, rows),
               "short GELU table");
  test_require(!asr::record_encoder_projection(batch, kernel, input, w2, shift, nullptr, out, 417),
               "projection row limit");
  test_require(batch.size() == 0, "no partial projections");
  test_ok(asr::record_encoder_projection(batch, kernel, input, w1, zero, &table, hidden, rows));
  test_ok(asr::record_encoder_projection(batch, kernel, hidden, w2, shift, nullptr, out, rows));
  test_ok(batch.prepare());
  test_ok(batch.run());
  test_ok(ctx.copy(result.data(), out.mapped(), out.size()));
  for (size_t i = 0; i < result.size(); ++i) {
    const auto expected = i >= rows * 1024 ? 0xa5a5 : i % 1024 == 0 ? 0x3f00 : i % 2048 == 1023 ? 0x3f57 : 0;
    test_require(result[i] == expected, "projected rows, bias and output guard");
  }
}
} // namespace
int main(int argc, char** argv) {
  test_require(argc == 2, "kernel directory argument");
  auto ctx = test_value(ZeContext::create(false));
  auto k = test_value(Qwen4ZeKernel::load(*ctx, argv[1], "asr_encoder_project"));
  test_require(k.kernel.info().subgroup_size == 8 && !k.kernel.info().spill_bytes &&
                   !k.kernel.info().private_bytes,
               "spill-free SIMD8");
  for (uint32_t n : {1u, 9u, 104u, 105u, 415u, 416u}) project(*ctx, k.kernel, n);
  for (uint32_t n : {1u, 2u, 13u, 39u, 103u, 104u}) {
    run(*ctx, k.kernel, n, nullptr);
    if (const char* dir = std::getenv("ZERO_ASR_ROW6_REFERENCE")) run(*ctx, k.kernel, n, dir);
  }
  for (uint32_t n : {105u, 415u, 416u}) run(*ctx, k.kernel, n, nullptr);
}

#include "qwen-asr/encoder_ops.hpp"
#include "core/test_support.hpp"
#include "runner/kernel.hpp"
#include <algorithm>
#include <cstdlib>
#include <cstdio>
#include <fstream>
#include <vector>
using namespace zero;
namespace {
std::vector<uint16_t> read(const std::string& path, size_t count) {
  std::ifstream f(path, std::ios::binary);
  test_require(bool(f), "open fixture");
  std::vector<uint16_t> v(count);
  f.read(reinterpret_cast<char*>(v.data()), std::streamsize(count * 2));
  test_require(bool(f) && f.peek() == EOF, "fixture size");
  return v;
}
void check(ZeContext& ctx, const ZeKernel& kernel, uint32_t rows, uint32_t first,
           const std::vector<uint16_t>& input, const std::vector<uint16_t>& weight,
           const std::vector<uint16_t>& bias, const std::vector<uint16_t>& expected) {
  auto x = test_value(ZeBuffer::create(ctx, (rows + first) * 1792, ZeMemory::device_unfilled));
  auto w = test_value(ZeBuffer::create(ctx, 1792, ZeMemory::device_unfilled));
  auto b = test_value(ZeBuffer::create(ctx, 1792, ZeMemory::device_unfilled));
  auto y = test_value(ZeBuffer::create(ctx, rows * 1792 + 64, ZeMemory::device_unfilled));
  std::vector<uint16_t> padded((rows + first) * 896, 0xdead), out(rows * 896 + 32, 0xdead);
  std::copy(input.begin(), input.end(), padded.begin() + first * 896);
  test_ok(ctx.copy(x.mapped(), padded.data(), x.size()));
  test_ok(ctx.copy(w.mapped(), weight.data(), w.size()));
  test_ok(ctx.copy(b.mapped(), bias.data(), b.size()));
  test_ok(ctx.copy(y.mapped(), out.data(), y.size()));
  auto batch = test_value(ZeBatch::create(ctx, 1));
  test_ok(asr::record_encoder_norm(batch, kernel, x, w, b, y, first, rows));
  test_ok(batch.prepare());
  test_ok(batch.run());
  test_ok(ctx.copy(out.data(), y.mapped(), y.size()));
  size_t bad = 0;
  for (size_t i = 0; i < expected.size(); ++i)
    if (out[i] != expected[i]) {
      if (bad < 8)
        std::fprintf(stderr, "row %zu col %zu got %04x expected %04x\n", i / 896, i % 896, out[i], expected[i]);
      ++bad;
    }
  std::fprintf(stderr, "norm rows=%u first=%u mismatches=%zu/%zu\n", rows, first, bad, expected.size());
  test_require(!bad, "BF16 result exact");
  test_require(
      std::all_of(out.begin() + std::ptrdiff_t(expected.size()), out.end(), [](auto v) { return v == 0xdead; }),
      "output guard");
}
} // namespace
int main(int argc, char** argv) {
  test_require(argc == 2, "usage: encoder_norm_test KERNEL_DIR");
  auto ctx = test_value(ZeContext::create(false));
  auto kernel = test_value(Qwen4ZeKernel::load(*ctx, argv[1], "asr_encoder_norm"));
  test_require(!kernel.kernel.info().spill_bytes && !kernel.kernel.info().private_bytes, "kernel spills");
  std::vector<uint16_t> x(896, 0x3f80), w(896, 0x3f80), b(896, 0x3f00), expected(896, 0x3f00);
  check(*ctx, kernel.kernel, 1, 1, x, w, b, expected);
  for (size_t i = 0; i < 896; ++i) {
    x[i] = uint16_t(0x3e00 + (i % 256));
    w[i] = 0;
    b[i] = uint16_t(0x3e00 + (i % 256));
    expected[i] = b[i];
  }
  check(*ctx, kernel.kernel, 1, 2, x, w, b, expected);
  std::fill(w.begin(), w.end(), 0x3f80);
  for (uint32_t rows : {105u, 415u, 416u}) {
    std::vector<uint16_t> input(rows * 896), result(rows * 896);
    for (uint32_t r = 0; r < rows; ++r) {
      std::fill_n(input.data() + r * 896, 896, r % 2 ? 0x4000 : 0x3f80);
      std::copy(b.begin(), b.end(), result.data() + r * 896);
    }
    check(*ctx, kernel.kernel, rows, 3, input, w, b, result);
  }
  auto small = test_value(ZeBuffer::create(*ctx, 1792, ZeMemory::device_unfilled));
  auto large_in = test_value(ZeBuffer::create(*ctx, 417 * 1792, ZeMemory::device_unfilled));
  auto large_out = test_value(ZeBuffer::create(*ctx, 417 * 1792, ZeMemory::device_unfilled));
  auto batch = test_value(ZeBatch::create(*ctx, 1));
  test_require(!asr::record_encoder_norm(batch, kernel.kernel, small, small, small, small, 0, 0),
               "empty rows rejected");
  test_require(!asr::record_encoder_norm(batch, kernel.kernel, large_in, small, small, large_out, 0, 417),
               "too many rows rejected");
  test_require(!asr::record_encoder_norm(batch, kernel.kernel, small, small, small, small, 0, 1),
               "overlap rejected");
  test_require(!asr::record_encoder_norm(batch, kernel.kernel, small, small, small, small, 0xffffffffu, 1),
               "offset extent rejected");
  if (const char* root = std::getenv("ZERO_ASR_ROW6_REFERENCE")) {
    auto weight = read(std::string(root) + "/norm.weight.bf16", 896),
         bias = read(std::string(root) + "/norm.bias.bf16", 896);
    for (uint32_t n : {1u, 2u, 13u, 39u, 103u, 104u}) {
      auto p = std::string(root) + "/" + std::to_string(n);
      auto input = read(p + ".input.bf16", n * 896), ref = read(p + ".norm.bf16", n * 896);
      check(*ctx, kernel.kernel, n, 3, input, weight, bias, ref);
    }
  }
}

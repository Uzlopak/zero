#include "qwen-asr/encoder_ops.hpp"
#include "core/test_support.hpp"
#include "runner/kernel.hpp"
#include <array>
#include <bit>
#include <algorithm>
#include <cstdio>
#include <cstdlib>
#include <fstream>
#include <vector>
using namespace zero;
static std::vector<uint16_t> read(const std::string& path, size_t count) {
  std::vector<uint16_t> v(count);
  std::ifstream f(path, std::ios::binary);
  test_require(bool(f.read(reinterpret_cast<char*>(v.data()), std::streamsize(count * 2))), "fixture read");
  return v;
}
static void check(ZeContext& ctx, const ZeKernel& kernel, uint32_t n, const char* dir) {
  size_t count = n * 896;
  std::vector<uint16_t> qkv(3 * count, 0), expected(count, 0), actual(count + 16, 0xa5a5);
  if (dir) {
    for (size_t p = 0; p < 3; ++p) {
      auto v =
          read(std::string(dir) + "/" + std::to_string(n) + "." + std::array{"q", "k", "v"}[p] + ".bf16", count);
      std::copy(v.begin(), v.end(), qkv.data() + p * count);
    }
    expected = read(std::string(dir) + "/" + std::to_string(n) + ".context.bf16", count);
  } else {
    for (size_t i = 0; i < count; ++i) {
      qkv[2 * count + i] = n == 1 ? uint16_t(0x3e00 + (i % 128)) : 0x3f80;
      expected[i] = qkv[2 * count + i];
      if (n == 1) {
        qkv[i] = uint16_t(0x3e00 + (i % 128));
        qkv[count + i] = uint16_t(0x3d80 + (i % 128));
      }
    }
  }
  if (!dir && n == 104) {
    // All queries in head zero select the same softmax. V isolates key 32.
    // Torch rounds its probability to 0x381f. A bare Xe reciprocal gives 0x3820.
    constexpr int8_t keys[104] = {
        -22,  -77,  1,    88,   117, -100, 38,   32,   -111, 51,   -111, -28, -33,  72,  -19,  112,  57,  -98,
        27,   113,  -126, 113,  -45, 82,   -108, 22,   101,  100,  -45,  5,   33,   -28, -7,   -104, 82,  -57,
        122,  -67,  -99,  -85,  15,  -5,   100,  43,   114,  -102, 108,  -57, 76,   86,  125,  -82,  -88, -90,
        -62,  110,  61,   16,   -20, 104,  -89,  -29,  74,   -27,  -91,  -7,  -121, 45,  78,   36,   113, 3,
        -117, -124, 51,   26,   -4,  -128, -86,  -100, -4,   -46,  -100, 115, 122,  65,  -102, -9,   123, -111,
        -57,  106,  37,   -104, 111, 64,   -111, -35,  115,  86,   54,   101, -79,  39,
    };
    for (size_t i = 0; i < n; ++i) {
      const auto offset = i * 896;
      qkv[offset] = 0x40f0; // 7.5
      qkv[count + offset] = uint16_t(std::bit_cast<uint32_t>(keys[i] / 16.0f) >> 16);
      qkv[2 * count + offset] = i == 32 ? 0x3f80 : 0;
      expected[offset] = 0x381f;
    }
  }
  auto in = test_value(ZeBuffer::create(ctx, qkv.size() * 2, ZeMemory::device_unfilled));
  auto out = test_value(ZeBuffer::create(ctx, actual.size() * 2, ZeMemory::device_unfilled));
  test_ok(ctx.copy(in.mapped(), qkv.data(), in.size()));
  test_ok(ctx.copy(out.mapped(), actual.data(), out.size()));
  auto batch = test_value(ZeBatch::create(ctx, 1));
  test_require(!asr::record_encoder_attention(batch, kernel, in, out, 0), "zero rows rejected");
  test_require(!asr::record_encoder_attention(batch, kernel, in, out, 105), "excess rows rejected");
  test_require(!asr::record_encoder_attention(batch, kernel, out, in, n), "short input rejected");
  test_require(!asr::record_encoder_attention(batch, kernel, in, in, n), "overlap rejected");
  auto alias = test_value(ZeBuffer::view(in, count, 2 * count));
  test_require(!asr::record_encoder_attention(batch, kernel, in, alias, n), "partial overlap rejected");
  auto misaligned = test_value(ZeBuffer::view(out, 1, count * 2));
  test_require(!asr::record_encoder_attention(batch, kernel, in, misaligned, n), "unaligned output rejected");
  test_require(batch.size() == 0, "no invalid dispatches");
  test_ok(asr::record_encoder_attention(batch, kernel, in, out, n));
  test_ok(batch.prepare());
  test_ok(batch.run());
  test_ok(ctx.copy(actual.data(), out.mapped(), out.size()));
  size_t bad = 0;
  for (size_t i = 0; i < count; ++i)
    if (actual[i] != expected[i]) {
      if (bad < 5) fprintf(stderr, "n=%u i=%zu actual=%04x expected=%04x\n", n, i, actual[i], expected[i]);
      ++bad;
    }
  fprintf(stderr, "n=%u mismatches=%zu/%zu\n", n, bad, count);
  test_require(!bad, "attention exact");
  for (size_t i = count; i < actual.size(); ++i) test_require(actual[i] == 0xa5a5, "output guard");
}
int main(int argc, char** argv) {
  test_require(argc == 2, "kernel directory argument");
  auto ctx = test_value(ZeContext::create(false));
  auto k = test_value(Qwen4ZeKernel::load(*ctx, argv[1], "asr_encoder_attention"));
  for (uint32_t n : {1u, 2u, 13u, 39u, 103u, 104u}) check(*ctx, k.kernel, n, nullptr);
  if (auto dir = std::getenv("ZERO_ASR_ROW6_REFERENCE"))
    for (uint32_t n : {1u, 2u, 13u, 39u, 103u, 104u}) check(*ctx, k.kernel, n, dir);
}

#include "core/test_support.hpp"
#include "ze/batch.hpp"
#include "ze/module.hpp"

#include <algorithm>
#include <cstdio>
#include <fstream>

namespace {
using namespace zero;
std::vector<uint32_t> read(const std::string& path) {
  std::ifstream file(path, std::ios::binary | std::ios::ate);
  test_require(bool(file), "open pinned resampler radix fixture");
  const auto size = file.tellg(); test_require(size > 0 && size % 4 == 0, "radix fixture length");
  std::vector<uint32_t> result(static_cast<size_t>(size) / 4);
  file.seekg(0); file.read(reinterpret_cast<char*>(result.data()), size);
  test_require(bool(file), "read radix fixture"); return result;
}
void check(ZeContext& ctx, const ZeKernel& kernel, const std::string& dir, uint32_t pass) {
  const auto prefix = dir + "/radb_pass" + std::to_string(pass);
  auto input = read(prefix + "_input.bin"), twiddle = read(prefix + "_twiddle.bin");
  auto expected = read(prefix + "_output.bin");
  constexpr size_t width = 2048;
  test_require(input.size() == expected.size() && input.size() % width == 0,
               "PFFFT radix fixture shape");
  const size_t blocks = input.size() / width;
  test_require(blocks > 1 && blocks <= UINT32_MAX / 512, "spectrum fixture block count");
  auto in = test_value(ZeBuffer::create(ctx, input.size() * 4, ZeMemory::device_unfilled));
  test_require(twiddle.size() == blocks * 512, "radix twiddle fixture shape");
  auto coef = test_value(ZeBuffer::create(ctx, twiddle.size() * 4, ZeMemory::device_unfilled));
  auto out = test_value(ZeBuffer::create(ctx, (input.size() + 32) * 4, ZeMemory::device_unfilled));
  test_ok(ctx.copy(coef.mapped(), twiddle.data(), coef.size()));
  auto batch = test_value(ZeBatch::create(ctx, 1));
  const uint32_t per_block = pass == 2 ? 264u : pass == 3 ? 288u : pass == 4 ? 384u : 512u;
  const auto count = static_cast<uint32_t>(blocks * per_block);
  test_ok(batch.add("resample_radf4_first", kernel, {1 + (count - 1) / 64,1,1}, {64,1,1},
                    {in,coef,out,ZeArg::u32(static_cast<uint32_t>(blocks)),ZeArg::u32(pass)}));
  test_ok(batch.prepare());
  std::vector<uint32_t> poison(input.size() + 32, 0x7fa12345), result(poison.size());
  for (int replay = 0; replay < 2; ++replay) {
    if (replay) {
      std::swap_ranges(input.begin(), input.begin() + static_cast<std::ptrdiff_t>(width), input.begin() + static_cast<std::ptrdiff_t>(width));
      std::swap_ranges(expected.begin(), expected.begin() + static_cast<std::ptrdiff_t>(width), expected.begin() + static_cast<std::ptrdiff_t>(width));
      std::swap_ranges(twiddle.begin(), twiddle.begin() + 512, twiddle.begin() + 512);
      test_ok(ctx.copy(coef.mapped(), twiddle.data(), coef.size()));
    }
    test_ok(ctx.copy(in.mapped(), input.data(), in.size()));
    test_ok(ctx.copy(out.mapped(), poison.data(), out.size()));
    test_ok(batch.run()); test_ok(ctx.copy(result.data(), out.mapped(), out.size()));
    size_t bad = 0;
    for (size_t i = 0; i < expected.size(); ++i) bad += result[i] != expected[i];
    std::fprintf(stderr, "%s pass=%u replay=%d bit_differences=%zu/%zu\n",dir.c_str(),pass,replay,bad,expected.size());
    test_require(bad == 0, "inverse radix-4 pass matches CPU stage exactly");
    test_require(std::equal(result.begin() + static_cast<std::ptrdiff_t>(expected.size()), result.end(),
                            poison.begin() + static_cast<std::ptrdiff_t>(expected.size())), "radix guard unchanged");
  }
}
}
int main(int argc, char** argv) {
  using namespace zero;
  test_require(argc == 4, "usage: resample_radf4_test KERNEL_BIN FIXTURE_44100 FIXTURE_48000");
  auto ctx = test_value(ZeContext::create(false)); auto module = test_value(ZeModule::load(*ctx, argv[1]));
  auto kernel = test_value(module.kernel("asr_resample_radb4_general"));
  test_require(kernel.info().spill_bytes == 0 && kernel.info().private_bytes == 0, "radix kernel spills");
  for (uint32_t pass : {2u,3u,4u,5u}) { check(*ctx,kernel,argv[2],pass); check(*ctx,kernel,argv[3],pass); }
}

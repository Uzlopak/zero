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
void check(ZeContext& ctx, const ZeKernel& kernel, const std::string& dir) {
  const auto prefix = dir + "/radf4_pass2";
  auto input = read(prefix + "_input.bin"), twiddle = read(prefix + "_twiddle.bin");
  auto expected = read(dir + "/radf4_pass4_output.bin");
  auto twiddle3=read(dir+"/radf4_pass3_twiddle.bin"),twiddle4=read(dir+"/radf4_pass4_twiddle.bin");
  constexpr size_t width = 2048;
  test_require(input.size() == expected.size() && input.size() % width == 0,
               "PFFFT radix fixture shape");
  const size_t blocks = input.size() / width;
  test_require(blocks > 1 && blocks <= UINT32_MAX / 512, "spectrum fixture block count");
  auto in = test_value(ZeBuffer::create(ctx, input.size() * 4, ZeMemory::device_unfilled));
  test_require(twiddle.size() == blocks * 512 && twiddle3.size()==twiddle.size() && twiddle4.size()==twiddle.size(), "radix twiddle fixture shape");
  for(size_t block=0;block<blocks;++block) {
    std::copy_n(twiddle3.begin()+static_cast<std::ptrdiff_t>(block*512+448),48,twiddle.begin()+static_cast<std::ptrdiff_t>(block*512+448));
    std::copy_n(twiddle4.begin()+static_cast<std::ptrdiff_t>(block*512+256),192,twiddle.begin()+static_cast<std::ptrdiff_t>(block*512+256));
  }
  auto coef = test_value(ZeBuffer::create(ctx, twiddle.size() * 4, ZeMemory::device_unfilled));
  auto out = test_value(ZeBuffer::create(ctx, (input.size() + 32) * 4, ZeMemory::device_unfilled));
  test_ok(ctx.copy(coef.mapped(), twiddle.data(), coef.size()));
  auto batch = test_value(ZeBatch::create(ctx, 1));
  test_ok(batch.add("radf4_fused",kernel,{static_cast<uint32_t>(blocks),1,1},{256,1,1},
                    {in,coef,out,ZeArg::u32(static_cast<uint32_t>(blocks))}));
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
    std::fprintf(stderr, "%s replay=%d bit_differences=%zu/%zu\n",dir.c_str(),replay,bad,expected.size());
    test_require(bad == 0, "general radix-4 pass matches CPU stage exactly");
    test_require(std::equal(result.begin() + static_cast<std::ptrdiff_t>(expected.size()), result.end(),
                            poison.begin() + static_cast<std::ptrdiff_t>(expected.size())), "radix guard unchanged");
  }
}
}
int main(int argc, char** argv) {
  using namespace zero;
  test_require(argc == 4, "usage: resample_radf4_test KERNEL_BIN FIXTURE_44100 FIXTURE_48000");
  auto ctx = test_value(ZeContext::create(false)); auto module = test_value(ZeModule::load(*ctx, argv[1]));
  auto kernel = test_value(module.kernel("asr_resample_radf4_three"));
  test_require(kernel.info().spill_bytes == 0 && kernel.info().private_bytes == 0, "radix kernel spills");
  check(*ctx,kernel,argv[2]);check(*ctx,kernel,argv[3]);
}

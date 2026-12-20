#include "core/test_support.hpp"
#include "format/safetensors.hpp"
#include "qwen-asr/stem_layout.hpp"
#include "qwen-asr/stem_conv1.hpp"
#include "ze/batch.hpp"
#include "ze/module.hpp"

#include <algorithm>
#include <cstdio>
#include <fstream>

namespace {
using namespace zero;
std::vector<uint8_t> read(const std::string& path) {
  std::ifstream file(path, std::ios::binary | std::ios::ate);
  test_require(bool(file), "open stem fixture");
  const auto size = file.tellg(); test_require(size > 0, "stem fixture length");
  std::vector<uint8_t> bytes(static_cast<size_t>(size)); file.seekg(0);
  file.read(reinterpret_cast<char*>(bytes.data()), size);
  test_require(bool(file), "read stem fixture"); return bytes;
}
void check(ZeContext& ctx, const ZeKernel& kernel, const ZeBuffer& weight, const ZeBuffer& bias,
           const std::string& dir, uint32_t frames) {
  const auto layout = test_value(asr::stem_layout(frames, 16));
  auto input = read(dir + "/" + std::to_string(frames) + ".input.bf16");
  auto expected = read(dir + "/" + std::to_string(frames) + ".conv1.bf16");
  const size_t count = layout.chunks.size() * 480 * 64 * layout.conv1_width;
  test_require(input.size() == layout.chunks.size() * 128 * layout.physical_frames * 2 &&
               expected.size() == count * 2, "reference stem shape");
  auto in = test_value(ZeBuffer::create(ctx, input.size(), ZeMemory::device_unfilled));
  auto out = test_value(ZeBuffer::create(ctx, (count + 32) * 2, ZeMemory::device_unfilled));
  std::vector<uint8_t> poison((count + 32) * 2, 0xa5), result(poison.size());
  auto batch = test_value(ZeBatch::create(ctx, 1));
  test_ok(asr::record_stem_conv1(batch,kernel,in,weight,bias,out,layout.physical_frames,
                                 static_cast<uint32_t>(layout.chunks.size())));
  test_ok(batch.prepare());
  for (int replay = 0; replay < 2; ++replay) {
    if (replay && frames == 100) {
      input = read(dir + "/100.alt.input.bf16");
      expected = read(dir + "/100.alt.conv1.bf16");
      test_require(input.size() == in.size() && expected.size() == count * 2, "changed-input fixture shape");
    }
    test_ok(ctx.copy(in.mapped(), input.data(), input.size()));
    test_ok(ctx.copy(out.mapped(), poison.data(), poison.size()));
    test_ok(batch.run()); test_ok(ctx.copy(result.data(), out.mapped(), result.size()));
    size_t differences = 0;
    for (size_t i = 0; i < count; ++i)
      differences += result[2*i] != expected[2*i] || result[2*i+1] != expected[2*i+1];
    std::fprintf(stderr, "conv1 frames=%u replay=%d bit_differences=%zu/%zu\n",frames,replay,differences,count);
    test_require(differences == 0, "conv1 GELU matches BF16 reference exactly");
    test_require(std::equal(result.begin() + static_cast<std::ptrdiff_t>(expected.size()), result.end(),
                            poison.begin() + static_cast<std::ptrdiff_t>(expected.size())), "conv1 guard unchanged");
  }
}
}
int main(int argc, char** argv) {
  using namespace zero;
  test_require(argc == 4, "usage: stem_conv1_test KERNEL_BIN MODEL_SAFETENSORS FIXTURE_DIR");
  auto file = test_value(SafeTensorsFile::open(argv[2]));
  const auto w = test_value(file.find("thinker.audio_tower.conv2d1.weight"));
  const auto b = test_value(file.find("thinker.audio_tower.conv2d1.bias"));
  test_require(w->dtype == "BF16" && w->shape == std::vector<uint64_t>({480,1,3,3}) &&
               b->dtype == "BF16" && b->shape == std::vector<uint64_t>({480}), "conv1 checkpoint schema");
  auto ctx = test_value(ZeContext::create(false)); auto module = test_value(ZeModule::load(*ctx, argv[1]));
  auto kernel = test_value(module.kernel("asr_stem_conv1"));
  test_require(kernel.info().spill_bytes == 0 && kernel.info().private_bytes == 0, "conv1 has no spills");
  auto weight = test_value(ZeBuffer::create(*ctx, w->bytes.size(), ZeMemory::device_unfilled));
  auto bias = test_value(ZeBuffer::create(*ctx, b->bytes.size(), ZeMemory::device_unfilled));
  test_ok(ctx->copy(weight.mapped(), w->bytes.data(), weight.size()));
  test_ok(ctx->copy(bias.mapped(), b->bytes.data(), bias.size()));
  auto tiny = test_value(ZeBuffer::create(*ctx, 64, ZeMemory::device_unfilled));
  auto invalid = test_value(ZeBatch::create(*ctx, 1));
  test_require(!asr::record_stem_conv1(invalid,kernel,tiny,weight,bias,tiny,0,1), "zero width rejected");
  test_require(!asr::record_stem_conv1(invalid,kernel,tiny,weight,bias,tiny,101,1), "oversized width rejected");
  test_require(!asr::record_stem_conv1(invalid,kernel,tiny,weight,bias,tiny,100,0), "empty chunks rejected");
  test_require(!asr::record_stem_conv1(invalid,kernel,tiny,weight,bias,tiny,100,UINT32_MAX), "overflow dimensions rejected");
  test_require(!asr::record_stem_conv1(invalid,kernel,tiny,weight,bias,tiny,100,1), "undersized buffers rejected");
  for (uint32_t frames : {1u,8u,9u,99u,100u,101u,201u,246u})
    check(*ctx, kernel, weight, bias, argv[3], frames);
}

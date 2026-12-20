#include "qwen-asr/stream_pcm.hpp"
#include "core/test_support.hpp"
#include "runner/kernel.hpp"
#include <bit>
#include <cstdint>
#include <initializer_list>
#include <vector>

using namespace zero;
namespace {
void check(ZeContext& ctx, const ZeKernel& kernel, uint32_t channels, std::initializer_list<uint32_t> prefixes) {
  asr::StreamPcm stream;
  std::vector<uint8_t> bytes;
  std::vector<float> expected;
  uint32_t previous = 0;
  for (uint32_t frames : prefixes) {
    bytes.resize(size_t(frames) * channels * 2);
    expected.resize(frames);
    for (uint32_t i = previous; i < frames; ++i) {
      int32_t sum = 0;
      for (uint32_t c = 0; c < channels; ++c) {
        const uint16_t bits = uint16_t((i * 7919u + c * 32767u) & 0xffffu);
        const size_t offset = (size_t(i) * channels + c) * 2;
        bytes[offset] = uint8_t(bits);
        bytes[offset + 1] = uint8_t(bits >> 8);
        sum += std::bit_cast<int16_t>(bits);
      }
      expected[i] = float(sum) / float(channels * 32768u);
    }
    auto batch = test_value(ZeBatch::create(ctx, 1));
    const audio::Pcm16View pcm{bytes, 16000, channels, channels * 2, frames};
    test_ok(stream.append(ctx, batch, kernel, pcm));
    const uint32_t stable = previous < 201 ? 0 : (previous - 40) / 160;
    const uint32_t first = stable > 2 ? stable - 2 : 0;
    test_require(stream.first_frame() == first && stream.samples() == frames, "sample range");
    test_require(stream.uploaded_bytes() == (frames - previous) * channels * 2, "suffix upload only");
    test_require(stream.retained_bytes() >= size_t(frames - first * 160) * sizeof(float) + stream.uploaded_bytes(),
                 "resident buffers cover live samples and uploaded suffix");
    test_ok(batch.prepare());
    test_ok(batch.run());
    const size_t count = frames - first * 160;
    std::vector<uint32_t> actual(count);
    test_ok(ctx.copy(actual.data(), stream.wave().mapped(), count * sizeof(float)));
    for (size_t i = 0; i < count; ++i)
      test_require(actual[i] == std::bit_cast<uint32_t>(expected[first * 160 + i]), "exact retained and new samples");
    previous = frames;
  }
  auto batch = test_value(ZeBatch::create(ctx, 1));
  const audio::Pcm16View same{bytes, 16000, channels, channels * 2, previous};
  test_require(!stream.append(ctx, batch, kernel, same), "unchanged stream rejected");
  const uint32_t other_channels = channels == 1 ? 2 : 1;
  std::vector<uint8_t> other(size_t(previous + 1) * other_channels * 2);
  const audio::Pcm16View changed{other, 16000, other_channels, other_channels * 2, previous + 1};
  test_require(!stream.append(ctx, batch, kernel, changed), "changed channel count rejected");
  auto short_pcm = same;
  short_pcm.bytes = short_pcm.bytes.first(short_pcm.bytes.size() - 1);
  test_require(!stream.append(ctx, batch, kernel, short_pcm), "truncated input rejected");
  test_require(batch.size() == 0, "invalid append records nothing");
}
} // namespace
int main(int argc, char** argv) {
  test_require(argc == 2, "usage: stream_pcm_test KERNEL_DIR");
  auto ctx = test_value(ZeContext::create(false));
  auto kernel = test_value(Qwen4ZeKernel::load(*ctx, argv[1], "asr_pcm16_to_f32"));
  for (uint32_t channels : {1u, 2u}) {
    check(*ctx, kernel.kernel, channels, {201u, 202u, 319u, 320u, 1000u, 1001u, 4097u});
    check(*ctx, kernel.kernel, channels, {32000u, 64000u});
  }
}

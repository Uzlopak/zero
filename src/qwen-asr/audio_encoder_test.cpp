#include "qwen-asr/audio_encoder.hpp"
#include "core/test_support.hpp"
#include "format/safetensors.hpp"
#include "ze/buffer.hpp"
#include <array>
#include <cstdio>
#include <cstdlib>
#include <string>
#include <vector>
using namespace zero;
int main(int argc, char** argv) {
  test_require(!asr::audio_encoder_rows(0), "empty audio rejected");
  test_require(!asr::audio_encoder_rows(200), "reflection needs 201 samples");
  test_require(test_value(asr::audio_encoder_rows(201)) == 1, "short audio row");
  test_require(test_value(asr::audio_encoder_rows(1600)) == 2, "ten mel frames");
  test_require(test_value(asr::audio_encoder_rows(16000)) == 13, "one-second rows");
  test_require(!asr::audio_encoder_rows(size_t(UINT32_MAX) + 1), "sample count bounded");
  const char* model = std::getenv("ZERO_ASR_TEST_MODEL");
  if (!model) return 0;
  test_require(argc == 2, "kernel directory required for model integration");
  auto file = test_value(SafeTensorsFile::open(std::string(model) + "/model.safetensors"));
  auto ctx = test_value(ZeContext::create(false));
  auto encoder = test_value(asr::AudioEncoder::load(*ctx, argv[1], file));
  constexpr size_t frames = 320;
  constexpr uint32_t rows = 1;
  std::vector<uint8_t> bytes(frames * 4);
  std::vector<float> mono(frames);
  for (size_t i = 0; i < frames; ++i) {
    const int16_t v = int16_t((int(i) * 97) % 20000 - 10000);
    mono[i] = float(v) / 32768.f;
    for (size_t c = 0; c < 2; ++c) {
      bytes[i * 4 + c * 2] = uint8_t(uint16_t(v));
      bytes[i * 4 + c * 2 + 1] = uint8_t(uint16_t(v) >> 8);
    }
  }
  audio::Pcm16View pcm{bytes, 16000, 2, 4, frames};
  auto a = test_value(ZeBuffer::create(*ctx, rows * 1024 * 2, ZeMemory::device_unfilled));
  auto b = test_value(ZeBuffer::create(*ctx, rows * 1024 * 2, ZeMemory::device_unfilled));
  test_ok(encoder.encode(pcm, a));
  test_ok(encoder.encode(mono, b));
  std::array<uint16_t, rows * 1024> x{}, y{};
  test_ok(ctx->copy(x.data(), a.mapped(), a.size()));
  test_ok(ctx->copy(y.data(), b.mapped(), b.size()));
  test_require(x == y, "PCM16 stereo and normalized mono produce identical output");
  {
    constexpr uint32_t long_frames = 256160;
    const uint32_t long_rows = test_value(asr::audio_encoder_rows(long_frames));
    test_require(long_rows > 208, "audio spans two complete encoder windows and a tail");
    std::vector<uint8_t> long_bytes(size_t(long_frames) * 2);
    std::vector<float> long_mono(long_frames);
    for (uint32_t i = 0; i < long_frames; ++i) {
      const int16_t v = int16_t(int(i * 97u % 20000u) - 10000);
      long_mono[i] = float(v) / 32768.f;
      long_bytes[size_t(i) * 2] = uint8_t(uint16_t(v));
      long_bytes[size_t(i) * 2 + 1] = uint8_t(uint16_t(v) >> 8);
    }
    audio::Pcm16View long_pcm{long_bytes, 16000, 1, 2, long_frames};
    auto pcm_out = test_value(ZeBuffer::create(*ctx, size_t(long_rows) * 2048, ZeMemory::device_unfilled));
    auto float_out = test_value(ZeBuffer::create(*ctx, size_t(long_rows) * 2048, ZeMemory::device_unfilled));
    test_ok(encoder.encode(long_pcm, pcm_out));
    test_ok(encoder.encode(long_mono, float_out));
    std::vector<uint16_t> pcm_bits(size_t(long_rows) * 1024), float_bits(size_t(long_rows) * 1024);
    test_ok(ctx->copy(pcm_bits.data(), pcm_out.mapped(), pcm_out.size()));
    test_ok(ctx->copy(float_bits.data(), float_out.mapped(), float_out.size()));
    test_require(pcm_bits == float_bits, "multi-window PCM16 and normalized mono output is identical");
  }
  pcm.sample_rate = 48000;
  test_require(!encoder.encode(pcm, a), "unsupported rate rejected");
  pcm.sample_rate = 16000;
  pcm.stride = 2;
  test_require(!encoder.encode(pcm, a), "invalid stride rejected");
  pcm.stride = 4;
  pcm.bytes = pcm.bytes.first(pcm.bytes.size() - 1);
  test_require(!encoder.encode(pcm, a), "truncated PCM rejected");
  test_require(!encoder.encode(std::span<const float>(mono.data(), 200), a), "short waveform rejected");
  auto small = test_value(ZeBuffer::create(*ctx, 2, ZeMemory::device_unfilled));
  test_require(!encoder.encode(mono, small), "undersized output rejected");
}

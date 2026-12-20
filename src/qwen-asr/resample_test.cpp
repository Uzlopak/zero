#include "qwen-asr/resample.hpp"
#include "core/test_support.hpp"

#include <algorithm>
#include <bit>
#include <cmath>
#include <cstdlib>
#include <cstring>
#include <fstream>
#include <limits>

namespace {
using namespace zero;
std::vector<uint8_t> read_bytes(const std::string& path) {
  std::ifstream file(path, std::ios::binary | std::ios::ate);
  test_require(bool(file), "open resampling fixture");
  const auto size = file.tellg(); test_require(size >= 0, "resampling fixture length");
  std::vector<uint8_t> data(static_cast<size_t>(size));
  file.seekg(0); file.read(reinterpret_cast<char*>(data.data()), size);
  test_require(bool(file), "read resampling fixture"); return data;
}
audio::Pcm16View view(const std::vector<uint8_t>& bytes, uint32_t rate, uint32_t channels) {
  return {bytes, rate, channels, channels * 2, static_cast<uint32_t>(bytes.size() / (channels * 2))};
}
void check_fixture(const std::string& dir, uint32_t rate, uint32_t channels, uint32_t frames) {
  const auto name = std::to_string(rate) + "-" + std::to_string(channels) + "-" + std::to_string(frames);
  auto pcm = read_bytes(dir + "/" + name + ".pcm16");
  auto expected = read_bytes(dir + "/" + name + ".f32");
  test_require(expected.size() % 4 == 0, "reference float alignment");
  const auto input = view(pcm, rate, channels);
  const std::vector<size_t> blocks = frames <= 5000
      ? std::vector<size_t>{1,17,137,4096,size_t(frames)}
      : std::vector<size_t>{137,4096,size_t(frames)};
  for (size_t block : blocks) {
    auto got = test_value(asr::resample_pcm16(input, expected.size() / 4, block));
    test_require(got.size() * sizeof(float) == expected.size(), "reference sample count");
    test_require(std::equal(expected.begin(), expected.end(), reinterpret_cast<const uint8_t*>(got.data())),
                 "resampled PCM exactly matches pinned reference");
    std::vector<float> into(got.size()+1,123.f);
    test_ok(asr::resample_pcm16_into(input, std::span<float>(into).first(got.size()), block));
    test_require(std::memcmp(got.data(),into.data(),got.size()*sizeof(float))==0,"caller-owned output matches vector reference bitwise");
    test_require(into.back()==123.f,"caller-owned output guard preserved");
    if(got.size()>1) test_require(!asr::resample_pcm16_into(input,std::span<float>(into).first(got.size()-1),block),"short output rejected");
  }
}
}
int main() {
  using namespace zero;
  for (uint32_t rate : {8000u,11025u,16000u,44100u,48000u,192000u}) for (uint32_t channels : {1u,2u}) {
    std::vector<uint8_t> silence(201 * channels * 2, 0);
    const auto input = view(silence, rate, channels);
    const size_t count = (uint64_t(input.frames) * 16000 + rate - 1) / rate;
    auto result = test_value(asr::resample_pcm16(input, count, 17));
    test_require(result.size() == count, "ceil output count");
    for (float value : result) test_require(std::bit_cast<uint32_t>(value) == 0, "silence remains +0");
    test_require(!asr::resample_pcm16(input, count - 1), "output limit is enforced");
    test_require(!asr::resample_pcm16(input, count, 0), "zero block is rejected");
  }
  for (size_t frames : {size_t(1),size_t(2)}) {
    std::vector<uint8_t> stereo(frames * 4);
    for (size_t i = 0; i < frames; ++i) {
      stereo[i * 4] = 0x00; stereo[i * 4 + 1] = 0x80;
      stereo[i * 4 + 2] = 0xff; stereo[i * 4 + 3] = 0x7f;
    }
    auto got = test_value(asr::resample_pcm16(view(stereo, 16000, 2), frames, 1));
    test_require(got.size() == frames, "short stereo is downmixed per frame");
    for (float value : got) test_require(value == -1.f / 65536.f, "short stereo channel mean");
  }
  std::vector<float> shared(201,0.f);
  audio::Pcm16View overlap{std::span<const uint8_t>(reinterpret_cast<const uint8_t*>(shared.data()),402),16000,1,2,201};
  test_require(!asr::resample_pcm16_into(overlap,shared),"overlapping caller output rejected");
  std::vector<uint8_t> bytes(404, 0);
  auto invalid = view(bytes, 48000, 1);
  invalid.channels = 3; test_require(!asr::resample_pcm16(invalid, 1000), "invalid channels rejected");
  invalid = view(bytes, 48000, 1); invalid.stride = 4;
  test_require(!asr::resample_pcm16(invalid, 1000), "invalid stride rejected");
  invalid = view(bytes, 48000, 1); invalid.sample_rate = 0;
  test_require(!asr::resample_pcm16(invalid, 1000), "invalid sample rate rejected");
  invalid = view(bytes, 48000, 1); invalid.frames++;
  test_require(!asr::resample_pcm16(invalid, 1000), "truncated input rejected");
  invalid = view(bytes, 48000, 1); invalid.frames = 0;
  test_require(!asr::resample_pcm16(invalid, 1000), "empty input rejected");
  if (const char* path = std::getenv("ZERO_ASR_RESAMPLE_REFERENCE_DIR"))
    for (uint32_t rate : {44100u,48000u}) for (uint32_t channels : {1u,2u})
      for (uint32_t frames : {1001u,4800u}) check_fixture(path, rate, channels, frames);
  if (const char* path = std::getenv("ZERO_ASR_RESAMPLE_EDGE_DIR"))
    for (uint32_t rate : {8000u,11025u,16000u,22050u,32000u,44100u,48000u,96000u,192000u})
      for (uint32_t channels : {1u,2u}) for (uint32_t frames : {1u,2u,3u,200u,201u,1001u})
        if (channels == 1 || frames >= 3) check_fixture(path, rate, channels, frames);
  for (const char* env : {"ZERO_ASR_RESAMPLE_LONG_DIR", "ZERO_ASR_RESAMPLE_PEAK_DIR"})
    if (const char* path = std::getenv(env)) for (uint32_t rate : {44100u,48000u})
      for (uint32_t channels : {1u,2u}) {
        check_fixture(path, rate, channels, rate + 1);
        if (std::string_view(env) == "ZERO_ASR_RESAMPLE_LONG_DIR") check_fixture(path, rate, channels, rate * 10 + 1);
      }
}

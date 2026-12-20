#include "qwen-asr/chunks.hpp"
#include "core/test_support.hpp"
#include "audio/wav.hpp"
#include <stop_token>
#include <cmath>
#include <limits>
#include <vector>
using namespace zero;
using namespace zero::asr;
static void eq(const std::vector<AudioChunk>& a, std::initializer_list<AudioChunk> b) {
  test_require(a.size() == b.size(), "chunk count");
  size_t i = 0;
  for (const auto& x : b) {
    test_require(a[i].offset == x.offset && a[i].frames == x.frames && a[i].padding == x.padding, "chunk fields");
    ++i;
  }
}
static void pcm_tests() {
  for (uint32_t channels : {1u, 2u}) {
    std::vector<uint8_t> bytes(319 * channels * 2);
    std::vector<float> mono(319);
    for (size_t i = 0; i < mono.size(); ++i) {
      int sum = 0;
      for (uint32_t c = 0; c < channels; ++c) {
        int16_t v = static_cast<int16_t>((i * 1259 + c * 32747) % 65536 - 32768);
        uint16_t bits = static_cast<uint16_t>(v);
        size_t j = (i * channels + c) * 2;
        bytes[j] = uint8_t(bits);
        bytes[j + 1] = uint8_t(bits >> 8);
        sum += v;
      }
      mono[i] = float(sum) * (channels == 1 ? 1.f / 32768.f : 1.f / 65536.f);
    }
    audio::Pcm16View pcm{bytes, 16000, channels, channels * 2, uint32_t(mono.size())};
    for (auto lim : {ChunkLimits{40, 7, 4, 8}, ChunkLimits{80, 30, 14, 8}, ChunkLimits{90, 40, 33, 8},
                     ChunkLimits{400, 1, 1, 8}}) {
      auto a = test_value(audio_chunks(pcm, lim));
      auto b = test_value(audio_chunks(mono, 16000, lim));
      test_require(a.size() == b.size(), "PCM chunk count matches float");
      for (size_t i = 0; i < a.size(); ++i)
        test_require(a[i].offset == b[i].offset && a[i].frames == b[i].frames && a[i].padding == b[i].padding,
                     "PCM chunk fields match float");
    }
    eq(test_value(audio_chunks(pcm)), {{0, mono.size(), 0}});
    auto bad = pcm;
    bad.sample_rate = 48000;
    test_require(!audio_chunks(bad), "non-16k rate rejected");
    bad = pcm;
    bad.frames = 0;
    test_require(!audio_chunks(bad), "empty PCM rejected");
    bad = pcm;
    bad.channels = 3;
    test_require(!audio_chunks(bad), "channel count rejected");
    bad = pcm;
    bad.stride = 0;
    test_require(!audio_chunks(bad), "stride rejected");
    bad = pcm;
    bad.bytes = bad.bytes.first(bad.bytes.size() - 1);
    test_require(!audio_chunks(bad), "unaligned final PCM frame rejected");
    test_require(!audio_chunks(pcm, ChunkLimits{0, 7, 4, 8}), "invalid PCM limits rejected");
    bad = pcm;
    --bad.frames;
    test_require(!audio_chunks(bad), "excess PCM bytes rejected");
    bad = pcm;
    ++bad.frames;
    test_require(!audio_chunks(bad), "truncated PCM rejected");
    std::stop_source cancelled;
    cancelled.request_stop();
    test_require(!audio_chunks(pcm, cancelled.get_token()), "cancelled planning rejected");
    test_require(!audio_chunks(pcm, ChunkLimits{40, 7, 4, 8}, cancelled.get_token()), "cancelled split rejected");
  }
  const uint32_t count = 1200u * 16000u + 1;
  for (uint32_t channels : {1u, 2u}) {
    std::vector<uint8_t> silence(size_t(count) * channels * 2);
    audio::Pcm16View pcm{silence, 16000, channels, channels * 2, count};
    eq(test_value(audio_chunks(pcm)), {{0, 1195u * 16000u, 0}, {1195u * 16000u, 5u * 16000u + 1, 0}});
    auto first = test_value(recording_chunk(pcm, 0, 1200));
    auto last = test_value(recording_chunk(pcm, first.end, 1200));
    test_require(first.end == 1195u * 16000u && last.end == count &&
                     first.audio.offset == 149u * 8 * 16000 && first.audio.frames == 3 * 16000 &&
                     last.audio.offset == first.end && last.audio.frames == 5 * 16000 + 1,
                 "incremental split preserves source positions through silence trimming");
  }
}
static void recording_tests() {
  constexpr uint32_t rate = 16000, frames = 29 * rate + 1;
  std::vector<uint8_t> bytes(frames * 2, 1);
  for (auto cut : {11u, 19u, 28u})
    std::fill_n(bytes.begin() + cut * rate * 2, 3200, uint8_t(0));
  audio::Pcm16View pcm{bytes, rate, 1, 2, frames};
  auto full = test_value(audio_chunks(pcm, {10 * rate, 5 * rate / 2, 1600, 8000}));
  size_t offset = 0;
  for (auto chunk : full) {
    auto next = test_value(recording_chunk(pcm, offset, 10));
    test_require(next.audio.offset == chunk.offset && next.audio.frames == chunk.frames &&
                     next.audio.padding == chunk.padding && next.end == chunk.offset + chunk.frames,
                 "incremental and whole-file planning agree before and after the target");
    offset = next.end;
  }
  test_require(offset == frames && !recording_chunk(pcm, frames, 10) &&
                   !recording_chunk(pcm, 0, 0) && !recording_chunk(pcm, 0, 1201), "recording bounds");
  pcm.frames = 10 * rate + 1;
  pcm.bytes = pcm.bytes.first(pcm.frames * 2);
  auto tail = test_value(recording_chunk(pcm, 10 * rate, 10));
  test_require(tail.audio.frames == 1 && tail.audio.padding == 7999, "pad only a short split tail");
  std::stop_source stop;
  stop.request_stop();
  test_require(!recording_chunk(pcm, 0, 10, stop.get_token()), "cancelled recording step");
  pcm.bytes = pcm.bytes.first(10);
  test_require(!recording_chunk(pcm, 0, 10), "truncated PCM rejected before slicing");
}
static void inference_windows() {
  constexpr size_t w = 8 * 16000, frames = 1200 * 16000 + 1;
  constexpr size_t split = 1195 * 16000;
  std::vector<uint8_t> bytes(frames * 4);
  audio::Pcm16View pcm{bytes, 16000, 2, 4, uint32_t(frames)};
  // A single low bit in the right channel and a later sample enclose an internal silent window.
  bytes[w * 4 + 2] = 1;
  bytes[(split - w - 1) * 4] = 1;
  eq(test_value(inference_chunks(pcm)), {{w, split - 2 * w, 0}, {split, frames - split, 0}});
  eq(test_value(audio_chunks(pcm)), {{0, split, 0}, {split, frames - split, 0}});
  std::vector<float> mono(frames);
  mono[w] = 1.f / 32768.f;
  mono[split - w - 1] = -1.f / 32768.f;
  eq(test_value(inference_chunks(mono)), {{w, split - 2 * w, 0}, {split, frames - split, 0}});
  eq(test_value(inference_chunks(std::span(mono).first(3 * w))), {{0, 3 * w, 0}});
  std::fill(mono.begin(), mono.end(), 0.f);
  eq(test_value(inference_chunks(mono)), {{149 * w, 3 * 16000, 0}, {split, frames - split, 0}});
  std::stop_source stop;
  stop.request_stop();
  test_require(!inference_chunks(pcm, stop.get_token()), "cancelled inference windows");
}

int main() {
  recording_tests();
  inference_windows();
  pcm_tests();
  ChunkLimits limits{20, 5, 4, 8};
  std::vector<float> v(50, 1.0f);
  test_require(!audio_chunks({}, 16000), "empty rejected");
  test_require(!audio_chunks(v, 0), "zero rate rejected");
  test_require(!audio_chunks(v, 16000, ChunkLimits{0, 5, 4, 8}), "zero limit rejected");
  test_require(!audio_chunks(v, 16000, ChunkLimits{20, 5, 0, 8}), "zero window rejected");
  v[0] = std::numeric_limits<float>::quiet_NaN();
  test_require(!audio_chunks(v, 16000, limits), "nan rejected");
  v[0] = std::numeric_limits<float>::infinity();
  test_require(!audio_chunks(v, 16000, limits), "infinity rejected");
  v[0] = 1.01f;
  test_require(!audio_chunks(v, 16000, limits), "out of range rejected");
  v[0] = 1;
  eq(test_value(audio_chunks(std::span(v).first(3), 16000, limits)), {{0, 3, 0}});
  eq(test_value(audio_chunks(std::span(v).first(20), 16000, limits)), {{0, 20, 0}});
  eq(test_value(audio_chunks(v, 16000, limits)), {{0, 15, 0}, {15, 15, 0}, {30, 20, 0}});
  std::fill(v.begin(), v.end(), 1.0f);
  v[16] = 0;
  v[17] = 0;
  v[18] = 0;
  v[19] = 0;
  eq(test_value(audio_chunks(std::span(v).first(21), 16000, limits)), {{0, 16, 0}, {16, 5, 3}});
  std::fill(v.begin(), v.end(), 0.0f);
  eq(test_value(audio_chunks(std::span(v).first(21), 16000, limits)), {{0, 15, 0}, {15, 6, 2}});
  eq(test_value(audio_chunks(std::span(v).first(21), 16000, ChunkLimits{20, 0, 4, 8})), {{0, 20, 0}, {20, 1, 7}});
  std::vector<float> near_tie(45, 0.5f);
  for (size_t i = 34; i <= 38; ++i) near_tie[i] = 0x1.fffffcp-2f;
  eq(test_value(audio_chunks(near_tie, 16000, ChunkLimits{30, 10, 14, 8})), {{0, 34, 0}, {34, 11, 0}});
  std::vector<float> large(1200u * 16000u + 1, 0.0f);
  eq(test_value(audio_chunks(std::span(large).first(large.size() - 1), 16000)), {{0, large.size() - 1, 0}});
  eq(test_value(audio_chunks(large, 16000)), {{0, 1195u * 16000u, 0}, {1195u * 16000u, 5u * 16000u + 1, 0}});
}

#include "qwen-asr/chunks.hpp"
#include <algorithm>
#include <cmath>
#include <bit>
#include <limits>

namespace zero::asr {
namespace {
// The pinned NumPy/OpenBLAS AVX2 dot reduces groups of 32 float products in
// four eight-lane accumulators. The other operand is exactly one.
float energy(std::span<const float> samples) {
  const size_t n = samples.size(), full = n >= 32 ? n / 32 * 32 : 0;
  float a[32] = {};
  for (size_t i = 0; i < full; i += 32)
    for (size_t j = 0; j < 32; ++j) a[j] += std::abs(samples[i + j]);
  if (n <= 11) {
    float sum = 0;
    for (float value : samples) sum += std::abs(value);
    return sum;
  }
  double tail = 0;
  for (size_t i = full; i < n; ++i) tail += std::abs(samples[i]);
  if (!full) return float(tail);
  float b[4];
  for (size_t j = 0; j < 4; ++j)
    b[j] = ((a[j] + a[j + 4]) + (a[j + 8] + a[j + 12])) + ((a[j + 16] + a[j + 20]) + (a[j + 24] + a[j + 28]));
  return float(tail + double((b[0] + b[1]) + (b[2] + b[3])));
}
} // namespace
namespace {
template <class Search>
Result<std::vector<AudioChunk>> plan(size_t size, ChunkLimits lim, std::stop_token stop, Search search) {
  if (!size || !lim.maximum || !lim.window)
    return failure("invalid audio chunk dimensions", ErrorCode::validation);
  if (stop.stop_requested()) return failure("ASR chunk planning cancelled", ErrorCode::validation);
  if (size <= lim.maximum) return std::vector<AudioChunk>{{0, size, 0}};
  std::vector<AudioChunk> result;
  size_t start = 0;
  while (size - start > lim.maximum) {
    if (stop.stop_requested()) return failure("ASR chunk planning cancelled", ErrorCode::validation);
    size_t cut = start + lim.maximum;
    size_t left = cut - start > lim.search ? cut - lim.search : start;
    size_t right = cut + std::min(lim.search, size - cut);
    size_t boundary = cut;
    if (right - left > lim.window) {
      ZERO_ASSIGN(region, search(left, right));
      size_t best = 0;
      float lowest = std::numeric_limits<float>::infinity();
      for (size_t p = 0; p <= region.size() - lim.window; ++p) {
        if ((p & 255u) == 0 && stop.stop_requested())
          return failure("ASR chunk planning cancelled", ErrorCode::validation);
        float value = energy(region.subspan(p, lim.window));
        if (value < lowest) {
          lowest = value;
          best = p;
          if (value == 0) break;
        }
      }
      size_t inner = best;
      float smallest = std::abs(region[best]);
      for (size_t p = best + 1; p < best + lim.window; ++p) {
        const float value = std::abs(region[p]);
        if (value < smallest) {
          smallest = value;
          inner = p;
        }
      }
      boundary = std::max(start + 1, left + inner);
    }
    size_t frames = boundary - start;
    result.push_back({start, frames, frames < lim.minimum ? lim.minimum - frames : 0});
    start = boundary;
  }
  size_t frames = size - start;
  result.push_back({start, frames, frames < lim.minimum ? lim.minimum - frames : 0});
  return result;
}
} // namespace
Result<std::vector<AudioChunk>> audio_chunks(std::span<const float> mono, uint32_t rate, ChunkLimits lim) {
  if (!rate || mono.empty() || !lim.maximum || !lim.window)
    return failure("invalid audio chunk dimensions", ErrorCode::validation);
  for (float x : mono)
    if (!std::isfinite(x) || x < -1.f || x > 1.f)
      return failure("audio chunks require finite normalized mono samples", ErrorCode::validation);
  return plan(mono.size(), lim, {}, [&](size_t left, size_t right) -> Result<std::span<const float>> {
    return mono.subspan(left, right - left);
  });
}
Result<std::vector<AudioChunk>> audio_chunks(const audio::Pcm16View& pcm, ChunkLimits lim, std::stop_token stop) {
  if (pcm.sample_rate != 16000 || (pcm.channels != 1 && pcm.channels != 2) || pcm.stride != pcm.channels * 2 ||
      !pcm.frames || size_t(pcm.frames) > pcm.bytes.size() / pcm.stride ||
      size_t(pcm.frames) * pcm.stride != pcm.bytes.size())
    return failure("invalid 16 kHz PCM16 audio chunk input", ErrorCode::validation);
  std::vector<float> scratch;
  return plan(pcm.frames, lim, stop, [&](size_t left, size_t right) -> Result<std::span<const float>> {
    scratch.resize(right - left);
    for (size_t i = 0; i < scratch.size(); ++i) {
      if ((i & 4095u) == 0 && stop.stop_requested())
        return failure("ASR chunk planning cancelled", ErrorCode::validation);
      const size_t base = (left + i) * pcm.stride;
      auto sample = [&](size_t offset) {
        uint16_t bits = uint16_t(pcm.bytes[offset]) | uint16_t(uint16_t(pcm.bytes[offset + 1]) << 8);
        return int32_t(std::bit_cast<int16_t>(bits));
      };
      int32_t sum = sample(base);
      if (pcm.channels == 2) sum += sample(base + 2);
      scratch[i] = float(sum) * (pcm.channels == 1 ? 1.f / 32768.f : 1.f / 65536.f);
    }
    return std::span<const float>(scratch);
  });
}
Result<std::vector<AudioChunk>> audio_chunks(const audio::Pcm16View& pcm, std::stop_token stop) {
  return audio_chunks(pcm, ChunkLimits{1200u * 16000u, 5u * 16000u, 1600u, 8000u}, stop);
}
Result<std::vector<AudioChunk>> audio_chunks(std::span<const float> mono, uint32_t rate) {
  if (size_t(rate) > std::numeric_limits<size_t>::max() / 1200)
    return failure("audio chunk sample count overflows", ErrorCode::validation);
  return audio_chunks(
      mono, rate,
      {size_t(rate) * 1200, size_t(rate) * 5, std::max(size_t(4), size_t(rate) / 10), size_t(rate) / 2});
}
} // namespace zero::asr

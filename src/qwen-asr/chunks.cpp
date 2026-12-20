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

namespace {
// Long runs of digital silence can hide speech at the end of a 20-minute prompt.
// Preserve the original split and every nonzero sample. Only skip complete
// eight-second encoder windows at the edges, leaving at least the minimum tail.
Status select_windows(std::span<AudioChunk> chunks, std::stop_token stop, const auto& silent) {
  constexpr size_t window = 8 * 16000, minimum = 16000 / 2;
  for (auto& chunk : chunks) {
    for (bool leading : {true, false}) {
      while (chunk.frames >= window + minimum) {
        if (stop.stop_requested()) return failure("ASR chunk planning cancelled");
        const auto first = chunk.offset + (leading ? 0 : chunk.frames - window);
        if (!silent(first, window)) break;
        if (leading) chunk.offset += window;
        chunk.frames -= window;
      }
    }
  }
  return {};
}
} // namespace

static Status select_pcm(std::span<AudioChunk> chunks, const audio::Pcm16View& pcm, std::stop_token stop) {
  return select_windows(chunks, stop, [&](size_t first, size_t count) {
    const auto bytes = pcm.bytes.subspan(first * pcm.stride, count * pcm.stride);
    return std::ranges::all_of(bytes, [](uint8_t b) { return b == 0; });
  });
}

Result<RecordingChunk> recording_chunk(const audio::Pcm16View& pcm, size_t offset, uint32_t seconds,
                                        std::stop_token stop) {
  if (!seconds || seconds > 1200 || offset >= pcm.frames || pcm.stride > 4 ||
      pcm.bytes.size() != size_t(pcm.frames) * pcm.stride)
    return failure("invalid recording interval or PCM extent");
  const size_t target = size_t(seconds) * 16000, search = std::min<size_t>(5 * 16000, target / 4);
  auto part = pcm;
  part.frames = uint32_t(std::min<size_t>(target + search, pcm.frames - offset));
  part.bytes = pcm.bytes.subspan(offset * pcm.stride, size_t(part.frames) * pcm.stride);
  ZERO_ASSIGN(chunks, audio_chunks(part, {target, search, 1600, 8000}, stop));
  auto chunk = chunks.front();
  chunk.offset += offset;
  const size_t end = offset + chunk.frames;
  if (pcm.frames > target) {
    if (chunk.frames < 8000) chunk.padding = 8000 - chunk.frames;
    ZERO_CHECK(select_pcm(std::span(&chunk, 1), pcm, stop));
  }
  return RecordingChunk{chunk, end};
}

Result<std::vector<AudioChunk>> inference_chunks(const audio::Pcm16View& pcm, std::stop_token stop) {
  ZERO_ASSIGN(chunks, audio_chunks(pcm, stop));
  if (chunks.size() > 1) ZERO_CHECK(select_pcm(chunks, pcm, stop));
  return chunks;
}

Result<std::vector<AudioChunk>> inference_chunks(std::span<const float> mono, std::stop_token stop) {
  if (stop.stop_requested()) return failure("ASR chunk planning cancelled");
  ZERO_ASSIGN(chunks, audio_chunks(mono, 16000));
  if (chunks.size() < 2) return chunks;
  ZERO_CHECK(select_windows(chunks, stop, [&](size_t first, size_t count) {
    return std::ranges::all_of(mono.subspan(first, count), [](float x) { return x == 0; });
  }));
  return chunks;
}
} // namespace zero::asr

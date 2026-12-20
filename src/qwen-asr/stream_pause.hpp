#pragma once
#include <algorithm>
#include <array>
#include <bit>
#include <cstdint>
#include <span>

namespace zero::asr::pause {
constexpr uint32_t rate = 16000, start = 25 * rate, target = 30 * rate, limit = 35 * rate;
constexpr uint32_t length = rate / 10, step = rate / 50;

inline uint64_t energy(std::span<const uint8_t> bytes) {
  // Pool squared PCM16 samples across channels. Opposite phases must not cancel.
  uint64_t sum = 0;
  for (size_t i = 0; i < bytes.size(); i += 2) {
    const auto bits = uint16_t(bytes[i] | uint16_t(bytes[i + 1]) << 8);
    const int32_t sample = std::bit_cast<int16_t>(bits);
    sum += uint64_t(sample * sample);
  }
  return sum;
}

// Called at the end of each candidate window. Never inspect future audio.
inline bool detected(std::span<const uint8_t> pcm, uint32_t stride, uint64_t& reference) {
  const size_t frames = pcm.size() / stride;
  if (frames >= limit) return true;
  if (frames < start + length || frames % step) return false;
  const auto bytes = length * stride;
  if (frames == start + length) {
    // The upper decile of non-overlapping 100 ms blocks resists isolated peaks.
    std::array<uint64_t, start / length> levels;
    for (size_t i = 0; i < levels.size(); ++i) levels[i] = energy(pcm.subspan(i * bytes, bytes));
    auto p = levels.begin() + levels.size() * 9 / 10;
    std::nth_element(levels.begin(), p, levels.end());
    reference = *p;
  }
  // Relax the threshold from about -30 dB at 25 s to -18 dB at 30 s.
  const auto remaining = target - std::min<size_t>(frames, target);
  const auto ratio = 64 + 960 * remaining / (target - start);
  return energy(pcm.last(bytes)) * ratio <= reference;
}
} // namespace zero::asr::pause

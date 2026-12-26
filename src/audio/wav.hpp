#pragma once
#include "core/status.hpp"
#include <cstdint>
#include <span>

namespace zero::audio {
struct Pcm16View {
  std::span<const uint8_t> bytes;
  uint32_t sample_rate, channels, stride, frames;
};

// The channel counts and rates read here and resampled for ASR.
[[nodiscard]] constexpr bool supported_pcm(uint32_t sample_rate, uint32_t channels) {
  return (channels == 1 || channels == 2) && sample_rate >= 8000 && sample_rate <= 192000;
}

// The PCM payload borrows the caller's RIFF buffer.
[[nodiscard]] Result<Pcm16View> parse_wav(std::span<const uint8_t> bytes, uint32_t max_frames);
}

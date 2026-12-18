#pragma once
#include "core/status.hpp"
#include <span>

namespace zero::audio {
struct Pcm16View {
  std::span<const uint8_t> bytes;
  uint32_t sample_rate, channels, stride, frames;
};

// The PCM payload borrows the caller's RIFF buffer.
[[nodiscard]] Result<Pcm16View> parse_wav(std::span<const uint8_t> bytes, uint32_t max_frames);
}

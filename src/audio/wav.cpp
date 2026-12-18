#include "audio/wav.hpp"

#include <algorithm>

namespace zero::audio {
namespace {
constexpr uint32_t kSampleRate = 16000;
constexpr uint32_t kFrameBytes = 2;

bool has_id(std::span<const uint8_t> header, std::string_view id) {
  return header.size() >= id.size() && std::ranges::equal(header.first(id.size()), id);
}

uint32_t read_le(std::span<const uint8_t> bytes) {
  uint32_t value = 0;
  for (size_t i = 0; i < bytes.size(); ++i) value |= uint32_t(bytes[i]) << (8 * i);
  return value;
}

std::unexpected<Error> malformed(std::string_view reason) {
  return failure("invalid WAV: " + std::string(reason), ErrorCode::validation);
}

[[nodiscard]] Status check_format(std::span<const uint8_t> fmt) {
  // PCM uses a 16-byte fmt chunk, or WAVEFORMATEX with a zero extension size.
  if (fmt.size() != 16 && (fmt.size() != 18 || read_le(fmt.subspan(16, 2)) != 0))
    return malformed("invalid PCM format chunk size");
  if (read_le(fmt.first(2)) != 1 || read_le(fmt.subspan(2, 2)) != 1 ||
      read_le(fmt.subspan(4, 4)) != kSampleRate || read_le(fmt.subspan(14, 2)) != 16)
    return failure("WAV input requires mono 16 kHz PCM16", ErrorCode::unsupported);
  if (read_le(fmt.subspan(8, 4)) != kSampleRate * kFrameBytes ||
      read_le(fmt.subspan(12, 2)) != kFrameBytes)
    return malformed("byte rate or block alignment disagrees with PCM format");
  return {};
}
}

Result<Pcm16View> parse_wav(std::span<const uint8_t> bytes, uint32_t max_frames) {
  if (bytes.size() < 12 || !has_id(bytes, "RIFF") || !has_id(bytes.subspan(8), "WAVE"))
    return malformed("expected a RIFF/WAVE header");
  if (read_le(bytes.subspan(4, 4)) != bytes.size() - 8)
    return malformed("RIFF size disagrees with the file length");

  bool has_format = false;
  std::optional<std::span<const uint8_t>> samples;
  auto chunks = bytes.subspan(12);
  while (!chunks.empty()) {
    if (chunks.size() < 8) return malformed("truncated chunk header");
    const auto id = chunks.first(4);
    const uint32_t size = read_le(chunks.subspan(4, 4));
    chunks = chunks.subspan(8);
    const size_t pad = size % 2;
    if (size > chunks.size() || pad > chunks.size() - size)
      return malformed("chunk or pad byte extends past RIFF");
    const auto payload = chunks.first(size);
    chunks = chunks.subspan(size_t(size) + pad);
    if (has_id(id, "fmt ")) {
      if (has_format) return malformed("duplicate format chunk");
      ZERO_CHECK(check_format(payload));
      has_format = true;
    } else if (has_id(id, "data")) {
      if (!has_format) return malformed("data chunk precedes format chunk");
      if (samples) return malformed("duplicate data chunk");
      samples = payload;
    }
  }

  if (!samples || samples->empty()) return malformed("missing or empty data chunk");
  if (samples->size() % kFrameBytes != 0) return malformed("partial PCM frame");
  const auto frames = static_cast<uint32_t>(samples->size() / kFrameBytes);
  if (frames > max_frames) return failure("WAV frame count exceeds the configured limit");
  return Pcm16View{*samples, kSampleRate, 1, kFrameBytes, frames};
}
}

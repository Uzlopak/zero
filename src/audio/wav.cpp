#include "audio/wav.hpp"

#include <algorithm>

namespace zero::audio {
namespace {
struct Format { uint32_t sample_rate, channels, stride; };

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

[[nodiscard]] Result<Format> check_format(std::span<const uint8_t> fmt) {
  // PCM uses a 16-byte fmt chunk, or WAVEFORMATEX with a zero extension size.
  if (fmt.size() != 16 && (fmt.size() != 18 || read_le(fmt.subspan(16, 2)) != 0))
    return malformed("invalid PCM format chunk size");
  const uint32_t channels = read_le(fmt.subspan(2, 2));
  const uint32_t rate = read_le(fmt.subspan(4, 4));
  if (read_le(fmt.first(2)) != 1 || (channels != 1 && channels != 2) ||
      rate < 8000 || rate > 192000 || read_le(fmt.subspan(14, 2)) != 16)
    return failure("WAV input requires mono or stereo PCM16 at 8–192 kHz", ErrorCode::unsupported);
  const uint32_t stride = channels * 2;
  if (read_le(fmt.subspan(8, 4)) != rate * stride || read_le(fmt.subspan(12, 2)) != stride)
    return malformed("byte rate or block alignment disagrees with PCM format");
  return Format{rate, channels, stride};
}
}

Result<Pcm16View> parse_wav(std::span<const uint8_t> bytes, uint32_t max_frames) {
  if (bytes.size() < 12 || !has_id(bytes, "RIFF") || !has_id(bytes.subspan(8), "WAVE"))
    return malformed("expected a RIFF/WAVE header");
  if (read_le(bytes.subspan(4, 4)) != bytes.size() - 8)
    return malformed("RIFF size disagrees with the file length");

  std::optional<Format> format;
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
      if (format) return malformed("duplicate format chunk");
      ZERO_ASSIGN(parsed, check_format(payload));
      format = parsed;
    } else if (has_id(id, "data")) {
      if (!format) return malformed("data chunk precedes format chunk");
      if (samples) return malformed("duplicate data chunk");
      samples = payload;
    }
  }

  if (!samples || samples->empty()) return malformed("missing or empty data chunk");
  if (samples->size() % format->stride != 0) return malformed("partial PCM frame");
  const auto count = samples->size() / format->stride;
  if (count > max_frames) return failure("WAV frame count exceeds the configured limit");
  return Pcm16View{*samples, format->sample_rate, format->channels, format->stride,
                   static_cast<uint32_t>(count)};
}
}

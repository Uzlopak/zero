#pragma once
#include "qwen-asr/transcriber.hpp"
#include <functional>

namespace zero::serve {
inline constexpr std::string_view transcription_path = "/v1/audio/transcriptions";
inline constexpr size_t http_body_limit = 8u << 20;
inline constexpr size_t image_body_limit = 32u << 20;  // /v1/images/: several uploaded pictures

// Views borrow the current HTTP body or decoded chat part through synchronous inference.
struct AudioUpload {
  audio::Pcm16View pcm{};
  std::string language;
  std::string_view prompt;
  bool plain = false;
};
using Transcribe = std::function<Result<asr::Transcription>(const AudioUpload&, const std::function<bool()>&)>;

[[nodiscard]] Result<audio::Pcm16View> audio_input(std::span<const uint8_t> bytes);
[[nodiscard]] Result<AudioUpload> parse_upload(std::string_view type, std::string_view body);
} // namespace zero::serve

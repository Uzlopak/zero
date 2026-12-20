#pragma once
#include "audio/wav.hpp"
#include <memory>
#include <span>
#include <string>

namespace zero {
class SafeTensorsFile;
class ZeBuffer;
class ZeContext;
namespace asr {
struct StreamFrontend;
struct Transcription;
struct WindowHistory {
  uint32_t samples = 0;
  float peak = 0;
  uint32_t reused = 0;
};
[[nodiscard]] uint32_t stable_audio_rows(uint32_t samples, float previous_peak, float current_peak);

// Number of 1024-wide BF16 output rows for a 16 kHz waveform.
[[nodiscard]] Result<uint32_t> audio_encoder_rows(size_t samples);

// Owns model weights and fixed workspaces; its context must outlive the encoder.
// Calls are synchronous and must be serialized on this instance.
class AudioEncoder {
public:
  [[nodiscard]] static Result<AudioEncoder> load(ZeContext& ctx, const std::string& dir,
                                                 const SafeTensorsFile& file);
  ~AudioEncoder();
  AudioEncoder(AudioEncoder&&) noexcept;
  AudioEncoder& operator=(AudioEncoder&&) noexcept;
  AudioEncoder(const AudioEncoder&) = delete;
  AudioEncoder& operator=(const AudioEncoder&) = delete;

  // Writes [audio_encoder_rows(samples),1024] BF16 to the caller's device buffer.
  [[nodiscard]] Status encode(const audio::Pcm16View& pcm, const ZeBuffer& output) {
    return encode(pcm, output, nullptr);
  }
  [[nodiscard]] Status encode(std::span<const float> mono, const ZeBuffer& output);

private:
  friend class Transcriber;
  // With history, append only to the same PCM stream. The first history->reused
  // rows are left unwritten and must already be represented in decoder KV.
  [[nodiscard]] Status encode(const audio::Pcm16View& pcm, const ZeBuffer& output, WindowHistory* history,
                              StreamFrontend* frontend = nullptr, Transcription* stats = nullptr);
  struct State;
  explicit AudioEncoder(std::unique_ptr<State> state);
  [[nodiscard]] Status run(const audio::Pcm16View* pcm, std::span<const float> mono, uint32_t samples,
                           uint32_t rows, const ZeBuffer& output, WindowHistory* history = nullptr,
                           StreamFrontend* frontend = nullptr, Transcription* stats = nullptr);
  std::unique_ptr<State> state_;
};
} // namespace asr
} // namespace zero

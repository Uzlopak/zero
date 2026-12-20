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
  [[nodiscard]] Status encode(const audio::Pcm16View& pcm, const ZeBuffer& output);
  [[nodiscard]] Status encode(std::span<const float> mono, const ZeBuffer& output);

private:
  struct State;
  explicit AudioEncoder(std::unique_ptr<State> state);
  [[nodiscard]] Status run(const audio::Pcm16View* pcm, std::span<const float> mono, uint32_t samples,
                           uint32_t rows, const ZeBuffer& output);
  std::unique_ptr<State> state_;
};
} // namespace asr
} // namespace zero

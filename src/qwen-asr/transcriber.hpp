#pragma once
#include "qwen-asr/stream.hpp"
#include "qwen-asr/chunks.hpp"
#include "audio/wav_file.hpp"

namespace zero::asr {
// Two independent calls can share decoder steps on one serial Level Zero queue.
// Additional callers wait for a slot. Input is borrowed until return.
class Transcriber {
public:
  [[nodiscard]] static Result<Transcriber> load(const std::string& model_dir);
  // The observer borrows each decoded piece before the transcript is joined.
  using ChunkObserver = std::function<void(const RecordingChunk&, std::string_view)>;
  [[nodiscard]] Result<Transcription> transcribe_file(const audio::WavFile& file, std::string_view language,
      std::string_view context, uint32_t max_tokens, uint32_t chunk_seconds = 1200,
      std::stop_token stop = {}, const ChunkObserver& observe = {});
  [[nodiscard]] Result<Transcription> transcribe(const audio::Pcm16View& pcm, std::string_view language,
                                                 std::string_view context, uint32_t max_tokens,
                                                 std::stop_token stop = {},
                                                 const std::function<bool()>& disconnected = {});
  [[nodiscard]] Result<Transcription> transcribe(std::span<const float> mono, std::string_view language,
                                                 std::string_view context, uint32_t max_tokens,
                                                 std::stop_token stop = {});
  // Streams retain the model. Serialize calls across all streams using the same queue.
  [[nodiscard]] Result<Stream> stream(uint32_t channels, std::string language, std::string context,
                                      uint32_t max_tokens, uint32_t capacity = Stream::maximum,
                                      StreamMode mode = StreamMode::reuse,
                                      StreamPolicy policy = StreamPolicy::pauses);
  ~Transcriber();
  Transcriber(Transcriber&&) noexcept;

private:
  struct Impl;
  explicit Transcriber(std::unique_ptr<Impl> impl);
  std::shared_ptr<Impl> impl_;
};
} // namespace zero::asr

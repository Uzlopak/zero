#pragma once
#include "audio/wav.hpp"
#include <memory>
#include <functional>
#include <stop_token>
#include <vector>

namespace zero::asr {
struct Transcription {
  std::string language, text;
  bool exhausted;
  std::vector<uint32_t> ids;
  double first_ms, decode_ms;
};

// A transcriber owns one serial Level Zero queue. Input is borrowed until return.
class Transcriber {
public:
  [[nodiscard]] static Result<Transcriber> load(const std::string& model_dir);
  [[nodiscard]] Result<Transcription> transcribe(const audio::Pcm16View& pcm, std::string_view language,
                                                 std::string_view context, uint32_t max_tokens,
                                                 std::stop_token stop = {},
                                                 const std::function<bool()>& disconnected = {});
  [[nodiscard]] Result<Transcription> transcribe(std::span<const float> mono, std::string_view language,
                                                 std::string_view context, uint32_t max_tokens,
                                                 std::stop_token stop = {});
  ~Transcriber();
  Transcriber(Transcriber&&) noexcept;

private:
  struct Impl;
  explicit Transcriber(std::unique_ptr<Impl> impl);
  std::unique_ptr<Impl> impl_;
};
} // namespace zero::asr

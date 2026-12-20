#pragma once
#include "audio/wav.hpp"
#include <functional>
#include <memory>
#include <stop_token>
#include <vector>

namespace zero {
class Tokenizer;
namespace asr {
enum class StreamMode { replay, reuse };
struct Transcription {
  std::string language, text;
  bool exhausted;
  std::vector<uint32_t> ids;
  double first_ms, decode_ms;
  uint32_t reused_rows = 0;
  size_t retained_kv_bytes = 0;
  size_t peak_kv_bytes = 0;
};
struct StreamUpdate {
  uint32_t frames;
  bool final;
  Transcription result;
};

[[nodiscard]] Result<std::string> stream_prefix(const Tokenizer&, std::string_view previous, bool tail);

// A partial replaces the last hypothesis. The sink borrows it only during the call.
class Stream {
public:
  using Replay =
      std::function<Result<Transcription>(const audio::Pcm16View&, std::string&, bool, std::stop_token)>;
  using Sink = std::function<Status(const StreamUpdate&)>;
  static constexpr uint32_t interval = 2 * 16000, maximum = 1200 * 16000;
  [[nodiscard]] static Result<Stream> create(uint32_t channels, Replay replay, uint32_t capacity = maximum);
  [[nodiscard]] Status push(std::span<const uint8_t> bytes, const Sink& emit, std::stop_token stop = {});
  [[nodiscard]] Result<StreamUpdate> finish(std::stop_token stop = {});
  size_t retained_pcm_bytes() const { return used_; }

private:
  Stream() = default;
  [[nodiscard]] Status update(bool tail, std::stop_token stop);
  void release();
  Replay replay_;
  std::unique_ptr<uint8_t[]> pcm_;
  size_t used_ = 0, limit_ = 0;
  uint32_t stride_ = 0;
  bool closed_ = false;
  std::string history_;
  StreamUpdate last_{};
};
} // namespace asr
} // namespace zero

#include "qwen-asr/stream.hpp"
#include "qwen-asr/tokenizer.hpp"
#include <algorithm>
#include <cstring>
#include <new>
#include <simdjson.h>

namespace zero::asr {
namespace {
// A byte-BPE budget can stop between the bytes of a single code point.
Status trim_incomplete(std::string& text) {
  if (simdjson::validate_utf8(text)) return {};
  size_t end = text.size();
  while (end && text.size() - end < 3 && (uint8_t(text[end - 1]) & 0xc0) == 0x80) --end;
  if (end) {
    const auto c = uint8_t(text[end - 1]);
    const size_t width = c >= 0xf0 && c <= 0xf4 ? 4 : c >= 0xe0 && c < 0xf0 ? 3 : c >= 0xc2 && c < 0xe0 ? 2 : 0;
    if (text.size() - end + 1 < width && simdjson::validate_utf8(std::string_view(text).substr(0, end - 1))) {
      text.resize(end - 1);
      return {};
    }
  }
  return failure("invalid UTF-8 in ASR stream");
}
} // namespace

Result<std::string> stream_prefix(const Tokenizer& tokenizer, std::string_view previous, bool tail) {
  ZERO_ASSIGN(ids, encode_text(tokenizer, previous));
  if (ids.empty()) return std::string{};
  // The reference keeps at least one token on a partial final chunk.
  size_t end = ids.size() > 5 ? ids.size() - 5 : size_t(tail);
  while (end) {
    ZERO_ASSIGN(prefix, tokenizer.decode(std::span(ids).first(end)));
    if (simdjson::validate_utf8(prefix) && (tail || !prefix.contains("\xef\xbf\xbd"))) return prefix;
    --end;
  }
  return std::string{};
}

Result<Stream> Stream::create(uint32_t channels, Replay replay, uint32_t capacity) {
  if ((channels != 1 && channels != 2) || !replay || capacity < 201 || capacity > maximum)
    return failure("invalid ASR stream configuration");
  Stream s;
  s.stride_ = 2 * channels;
  s.limit_ = size_t(capacity) * s.stride_;
  // Leave pages untouched until arrival. The growing PCM view never relocates or copies prior blocks.
  s.pcm_.reset(new (std::nothrow) uint8_t[s.limit_]);
  if (!s.pcm_) return failure("cannot reserve ASR stream storage", ErrorCode::io);
  s.replay_ = std::move(replay);
  return s;
}

Status Stream::update(bool tail, std::stop_token stop) {
  const uint32_t frames = uint32_t(used_ / stride_);
  if (stop.stop_requested()) return failure("ASR stream cancelled");
  if (last_.frames < 2 * interval) history_.clear();
  const audio::Pcm16View pcm{{pcm_.get(), used_}, 16000, stride_ / 2, stride_, frames};
  ZERO_ASSIGN(result, replay_(pcm, history_, tail, stop));
  if (stop.stop_requested()) return failure("ASR stream cancelled");
  if (result.exhausted) {
    ZERO_CHECK(trim_incomplete(history_));
    ZERO_CHECK(trim_incomplete(result.text));
  }
  last_ = {frames, tail, std::move(result)};
  return {};
}

void Stream::release() {
  replay_ = {};
  pcm_.reset();
  used_ = 0;
  history_.clear();
  last_.result.retained_kv_bytes = 0;
}

Status Stream::push(std::span<const uint8_t> bytes, const Sink& emit, std::stop_token stop) {
  if (!pcm_ || closed_ || !emit) return failure("invalid or closed ASR stream");
  if (bytes.size() > limit_ - used_) return failure("ASR stream exceeds its frame limit");
  // A failure after a partial emission cannot be retried without duplicating output.
  closed_ = true;
  if (stop.stop_requested()) {
    release();
    return failure("ASR stream cancelled");
  }
  const size_t block = interval * stride_;
  while (!bytes.empty()) {
    const size_t n = std::min(bytes.size(), block - used_ % block);
    std::memcpy(pcm_.get() + used_, bytes.data(), n);
    used_ += n;
    bytes = bytes.subspan(n);
    if (used_ % block == 0) {
      auto status = update(false, stop);
      if (status) status = emit(last_);
      if (!status) {
        release();
        return status;
      }
    }
  }
  closed_ = false;
  return {};
}

Result<StreamUpdate> Stream::finish(std::stop_token stop) {
  if (!pcm_ || closed_) return failure("ASR stream is closed");
  closed_ = true;
  Status status;
  if (stop.stop_requested())
    status = failure("ASR stream cancelled");
  else if (used_ % stride_ || used_ / stride_ < 201)
    status = failure("incomplete or too short PCM16 stream");
  else if (used_ / stride_ != last_.frames)
    status = update(true, stop);
  else
    last_.result.reused_rows = 0;
  release();
  ZERO_CHECK(status);
  last_.final = true;
  return std::move(last_);
}
} // namespace zero::asr

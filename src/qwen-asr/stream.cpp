#include "qwen-asr/stream.hpp"
#include "qwen-asr/stream_pause.hpp"
#include "qwen-asr/output.hpp"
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

Result<Stream> Stream::create(uint32_t channels, Replay replay, uint32_t capacity, StreamPolicy policy,
                              std::function<void()> reset) {
  if ((channels != 1 && channels != 2) || !replay || capacity < 201 || capacity > maximum)
    return failure("invalid ASR stream configuration");
  Stream s;
  s.stride_ = 2 * channels;
  s.limit_ = size_t(capacity) * s.stride_;
  s.policy_ = policy;
  const auto frames = policy == StreamPolicy::pauses ? std::min(capacity, pause::limit) : capacity;
  s.pcm_.reset(new (std::nothrow) uint8_t[size_t(frames) * s.stride_]);
  if (!s.pcm_) return failure("cannot reserve ASR stream storage", ErrorCode::io);
  s.replay_ = std::move(replay);
  s.reset_ = std::move(reset);
  return s;
}

Status Stream::update(bool tail, bool commit, std::stop_token stop) {
  if (stop.stop_requested()) return failure("ASR stream cancelled");
  if (updates_ < 2) history_.clear();
  auto frames = uint32_t(used_ / stride_);
  // EOF can follow a reset by only one sample. Padding never advances source time.
  if (frames < 201) {
    frames = 8000;
    std::memset(pcm_.get() + used_, 0, size_t(frames) * stride_ - used_);
  }
  const audio::Pcm16View pcm{{pcm_.get(), size_t(frames) * stride_}, 16000, stride_ / 2, stride_, frames};
  ZERO_ASSIGN(result, replay_(pcm, history_, tail, stop));
  if (stop.stop_requested()) return failure("ASR stream cancelled");
  if (result.exhausted) {
    ZERO_CHECK(trim_incomplete(history_));
    ZERO_CHECK(trim_incomplete(result.text));
  }
  ++updates_;
  result.exhausted |= exhausted_;
  if (!committed_text_.empty()) {
    std::string joined = committed_text_;
    append_segment(joined, result.text, previous_language_, result.language);
    result.text = std::move(joined);
  }
  if (!result.language.empty() && result.language != previous_language_) {
    if (commit) previous_language_ = result.language;
    if (!languages_.empty()) result.language = languages_ + ',' + result.language;
  } else {
    result.language = languages_;
  }
  const auto received = uint32_t(total_ / stride_);
  if (commit) {
    if (reset_) reset_();
    result.retained_kv_bytes = 0;
    result.frontend_retained_bytes = 0;
    committed_text_ = result.text;
    languages_ = result.language;
    exhausted_ = result.exhausted;
    used_ = 0;
    updates_ = 0;
    history_.clear();
  }
  last_ = {received, false, std::move(result), received - uint32_t(used_ / stride_), committed_text_.size()};
  return {};
}

void Stream::release() {
  replay_ = {};
  reset_ = {};
  pcm_.reset();
  used_ = 0;
  history_.clear();
  committed_text_.clear();
  last_.result.retained_kv_bytes = 0;
  last_.result.frontend_retained_bytes = 0;
}

Status Stream::consume(std::span<const uint8_t> bytes, const Sink& emit, std::stop_token stop) {
  const auto block = interval * stride_;
  while (!bytes.empty()) {
    if (stop.stop_requested()) return failure("ASR stream cancelled");
    size_t n = std::min(bytes.size(), block - total_ % block);
    if (policy_ == StreamPolicy::pauses) {
      const auto first = (pause::start + pause::length) * stride_;
      const auto step = pause::step * stride_;
      n = std::min(n, used_ < first ? first - used_ : step - used_ % step);
    }
    std::memcpy(pcm_.get() + used_, bytes.data(), n);
    used_ += n;
    total_ += n;
    bytes = bytes.subspan(n);
    const bool hop = total_ % block == 0;
    const bool cut = policy_ == StreamPolicy::pauses && used_ % stride_ == 0 &&
                     pause::detected({pcm_.get(), used_}, stride_, reference_energy_);
    if (hop || cut) ZERO_CHECK(update(!hop, cut, stop));
    if (hop) ZERO_CHECK(emit(last_));
  }
  return {};
}

Status Stream::push(std::span<const uint8_t> bytes, const Sink& emit, std::stop_token stop) {
  if (!pcm_ || closed_ || !emit) return failure("invalid or closed ASR stream");
  if (bytes.size() > limit_ - total_) return failure("ASR stream exceeds its frame limit");
  closed_ = true;
  auto status = stop.stop_requested() ? Status(failure("ASR stream cancelled")) : consume(bytes, emit, stop);
  if (!status) release();
  else closed_ = false;
  return status;
}

Result<StreamUpdate> Stream::finish(std::stop_token stop) {
  if (!pcm_ || closed_) return failure("ASR stream is closed");
  closed_ = true;
  Status status;
  if (stop.stop_requested())
    status = failure("ASR stream cancelled");
  else if (total_ % stride_ || total_ / stride_ < 201)
    status = failure("incomplete or too short PCM16 stream");
  else if (total_ / stride_ != last_.frames)
    status = update(true, false, stop);
  else {
    last_.result.reused_rows = 0;
    last_.result.frontend_upload_bytes = 0;
    last_.result.frontend_stft_frames = 0;
    last_.result.frontend_ms = 0;
  }
  release();
  ZERO_CHECK(status);
  last_.final = true;
  return std::move(last_);
}
} // namespace zero::asr

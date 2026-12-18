#include "serve/reply.hpp"
#include "serve/reply_call.hpp"
#include "serve/json.hpp"

#include <algorithm>

namespace zero::serve {
namespace {
constexpr std::string_view whitespace = " \t\r\n";

// Length of the longest tail of `text` that could grow into `marker`.
size_t partial(std::string_view text, std::string_view marker) {
  for (size_t n = std::min(marker.size() - 1, text.size()); n; --n)
    if (text.ends_with(marker.substr(0, n))) return n;
  return 0;
}

class TaggedParser : public ReplyParser {
 public:
  TaggedParser(ToolSchemas schemas, bool reasoning, bool parallel)
      : schemas_(std::move(schemas)), mode_(reasoning ? Mode::reasoning : Mode::content), parallel_(parallel) {}
  bool in_reasoning() const override { return mode_==Mode::reasoning; }

  Result<ReplyDelta> push(int32_t, std::string_view piece) override {
    held_ += piece;
    ReplyDelta delta;
    while (true) {
      ZERO_ASSIGN(again, step(delta));
      if (!again) break;
    }
    return delta;
  }
  Result<ReplyDelta> finish(bool truncated) override {
    ReplyDelta delta;
    if (mode_ == Mode::call && !truncated)
      return failure("the model ended an incomplete tool call", ErrorCode::validation);
    // At an intentional limit the caller reports truncation; ordinary EOF above is an error.
    if (mode_ != Mode::call) {
      const auto last = held_.find_last_not_of(whitespace);
      emit(delta, std::string_view(held_).substr(0, last == std::string::npos ? 0 : last + 1));
    }
    held_.clear();
    return delta;
  }

 private:
  enum class Mode { content, reasoning, call };

  void emit(ReplyDelta& delta, std::string_view text) {
    if (!started_) text.remove_prefix(std::min(text.find_first_not_of(whitespace), text.size()));
    if (text.empty()) return;
    started_ = true;
    (mode_ == Mode::reasoning ? delta.reasoning : delta.content) += text;
  }
  // Emits what cannot belong to a marker; returns true after consuming one.
  Result<bool> step(ReplyDelta& delta) {
    constexpr std::string_view think = "<think>", thought = "</think>", call = "<tool_call>", called = "</tool_call>";
    if (mode_ == Mode::call) {
      const auto end = held_.find(called);
      if (end == std::string::npos) return false;
      ZERO_ASSIGN(parsed, parse_tagged_call(std::string_view(held_).substr(0, end), schemas_));
      delta.calls.push_back(std::move(parsed));
      held_.erase(0, end + called.size());
      // Generation ends at this marker, even if the token extends past it.
      if (!parallel_) held_.clear();
      mode_ = Mode::content;
      started_ = false;
      return true;
    }
    const std::string_view first = mode_ == Mode::reasoning ? thought : think;
    const std::string_view second = mode_ == Mode::reasoning ? std::string_view{} : call;
    auto at = held_.find(first);
    std::string_view marker = first;
    if (!second.empty() && held_.find(second) < at) {
      at = held_.find(second);
      marker = second;
    }
    size_t end = at;
    if (at == std::string::npos) {
      size_t keep = partial(held_, first);
      if (!second.empty()) keep = std::max(keep, partial(held_, second));
      end = held_.size() - keep;
    }
    // Trailing space stays held: a marker may follow and discard it.
    const auto last = std::string_view(held_).substr(0, end).find_last_not_of(whitespace);
    size_t visible = last == std::string_view::npos ? 0 : last + 1;
    if (at == std::string::npos) visible = utf8_complete(std::string_view(held_).substr(0, visible));
    emit(delta, std::string_view(held_).substr(0, visible));
    if (at == std::string::npos) {
      held_.erase(0, visible);
      return false;
    }
    held_.erase(0, at + marker.size());
    mode_ = marker == think ? Mode::reasoning : marker == call ? Mode::call : Mode::content;
    started_ = false;
    return true;
  }

  ToolSchemas schemas_;
  Mode mode_;
  bool parallel_;
  std::string held_;
  bool started_ = false;  // the current segment has visible text
};

class RawParser : public ReplyParser {
 public:
  Result<ReplyDelta> push(int32_t, std::string_view piece) override {
    held_ += piece;
    const auto n = utf8_complete(held_);
    ReplyDelta delta{held_.substr(0, n), {}, {}};
    held_.erase(0, n);
    return delta;
  }
  Result<ReplyDelta> finish(bool) override { return ReplyDelta{std::exchange(held_, {}), {}, {}}; }
 private:
  std::string held_;
};
}

std::unique_ptr<ReplyParser> tagged_parser(ToolSchemas schemas, bool starts_in_reasoning, bool parallel_tool_calls) {
  return std::make_unique<TaggedParser>(std::move(schemas), starts_in_reasoning, parallel_tool_calls);
}
std::unique_ptr<ReplyParser> raw_parser() { return std::make_unique<RawParser>(); }

std::string StopFilter::push(std::string_view text) {
  if (stopped_) return {};
  held_ += text;
  size_t at = std::string::npos, keep = 0;
  for (const auto& stop : stops_) {
    const auto found=held_.find(stop);
    if (found<at) { at=found; matched_=stop; }
    keep = std::max(keep, partial(held_, stop));
  }
  if (at != std::string::npos) {
    stopped_ = true;
    auto out = held_.substr(0, at);
    held_.clear();
    return out;
  }
  const auto n = utf8_complete(std::string_view(held_).substr(0, held_.size() - keep));
  auto out = held_.substr(0, n);
  held_.erase(0, n);
  return out;
}
std::string StopFilter::finish() { return std::exchange(held_, {}); }
}

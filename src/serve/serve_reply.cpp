#include "serve/serve_reply.hpp"
#include "serve/serve_json.hpp"

#include <algorithm>
#include <simdjson.h>

namespace zero::serve {
namespace {
constexpr std::string_view whitespace = " \t\r\n";

// Length of the longest tail of `text` that could grow into `marker`.
size_t partial(std::string_view text, std::string_view marker) {
  for (size_t n = std::min(marker.size() - 1, text.size()); n; --n)
    if (text.ends_with(marker.substr(0, n))) return n;
  return 0;
}

std::string_view strip_newline(std::string_view text) {
  if (text.starts_with('\n')) text.remove_prefix(1);
  if (text.ends_with('\n')) text.remove_suffix(1);
  return text;
}

// <function=name> followed by <parameter=key> blocks.
std::optional<ToolCall> parse_call(std::string_view body, const ToolSchemas& schemas) {
  const auto skip = [&] { body.remove_prefix(std::min(body.find_first_not_of(whitespace), body.size())); };
  const auto tagged = [&](std::string_view open) -> std::optional<std::string_view> {
    skip();
    const auto close = body.find('>');
    if (!body.starts_with(open) || close == std::string_view::npos) return {};
    const auto name = body.substr(open.size(), close - open.size());
    body.remove_prefix(close + 1);
    return name;
  };
  const auto name = tagged("<function=");
  if (!name || name->empty()) return {};
  const auto types = schemas.find(*name);
  std::string arguments = "{";
  while (true) {
    skip();
    if (body.starts_with("</function>")) break;
    const auto key = tagged("<parameter=");
    if (!key) return {};
    const auto end = body.find("</parameter>");
    if (end == std::string_view::npos) return {};
    const auto value = strip_newline(body.substr(0, end));
    body.remove_prefix(end + std::string_view("</parameter>").size());
    std::string encoded = json_quote(value);
    if (types != schemas.end()) {
      const auto type = types->second.find(std::string(*key));
      if (type != types->second.end() && type->second != "string") {
        simdjson::dom::parser parser;
        simdjson::dom::element parsed;
        if (!parser.parse(value.data(), value.size()).get(parsed)) encoded = simdjson::minify(parsed);
      }
    }
    if (arguments.size() > 1) arguments += ',';
    arguments += json_quote(*key) + ":" + encoded;
  }
  return ToolCall{std::string(*name), arguments + "}"};
}

class TaggedParser : public ReplyParser {
 public:
  TaggedParser(ToolSchemas schemas, bool reasoning)
      : schemas_(std::move(schemas)), mode_(reasoning ? Mode::reasoning : Mode::content) {}

  Result<ReplyDelta> push(int32_t, std::string_view piece) override {
    held_ += piece;
    ReplyDelta delta;
    while (step(delta)) {}
    return delta;
  }
  Result<ReplyDelta> finish() override {
    ReplyDelta delta;
    // An unfinished tool call is dropped; unfinished markers were plain text.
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
  bool step(ReplyDelta& delta) {
    constexpr std::string_view think = "<think>", thought = "</think>", call = "<tool_call>", called = "</tool_call>";
    if (mode_ == Mode::call) {
      const auto end = held_.find(called);
      if (end == std::string::npos) return false;
      if (auto parsed = parse_call(std::string_view(held_).substr(0, end), schemas_))
        delta.calls.push_back(std::move(*parsed));
      else delta.content += std::string(call) + held_.substr(0, end + called.size());
      held_.erase(0, end + called.size());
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
  Result<ReplyDelta> finish() override { return ReplyDelta{std::exchange(held_, {}), {}, {}}; }
 private:
  std::string held_;
};
}

std::unique_ptr<ReplyParser> tagged_parser(ToolSchemas schemas, bool starts_in_reasoning) {
  return std::make_unique<TaggedParser>(std::move(schemas), starts_in_reasoning);
}
std::unique_ptr<ReplyParser> raw_parser() { return std::make_unique<RawParser>(); }

std::string StopFilter::push(std::string_view text) {
  if (stopped_) return {};
  held_ += text;
  size_t at = std::string::npos, keep = 0;
  for (const auto& stop : stops_) {
    at = std::min(at, held_.find(stop));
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

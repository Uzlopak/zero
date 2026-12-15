#include "serve/json.hpp"
#include "serve/reply.hpp"

#include <simdjson.h>

namespace zero::serve {
namespace {
// Channel boundaries are token IDs, so text that spells a delimiter cannot close one.
class ChannelParser : public ReplyParser {
 public:
  ChannelParser(ChannelIds ids, std::optional<int32_t> open) : ids_(std::move(ids)), channel_(open.value_or(-1)) {}

  Result<ReplyDelta> push(int32_t token, std::string_view piece) override {
    ReplyDelta delta;
    if (token == ids_.model) {
      name_.clear();
      channel_ = -1;
    } else if (channel_ < 0) {
      if (token == ids_.text || token == ids_.thinking || token == ids_.invoke) channel_ = token;
      else if (!ids_.special(token)) name_ += piece;
    } else if (token == ids_.end) {
      ZERO_CHECK(close(delta));
    } else if (!ids_.special(token)) {
      held_ += piece;
      if (channel_ != ids_.invoke) flush(delta, utf8_complete(held_));
    }
    return delta;
  }
  Result<ReplyDelta> finish(bool truncated) override {
    ReplyDelta delta;
    if (channel_ == ids_.invoke && !truncated)
      return failure("the model ended an incomplete tool call", ErrorCode::validation);
    if (channel_ >= 0 && channel_ != ids_.invoke) flush(delta, held_.size());
    held_.clear();
    return delta;
  }

 private:
  void flush(ReplyDelta& delta, size_t n) {
    (channel_ == ids_.thinking ? delta.reasoning : delta.content) += held_.substr(0, n);
    held_.erase(0, n);
  }
  [[nodiscard]] Status close(ReplyDelta& delta) {
    if (channel_ != ids_.invoke) flush(delta, held_.size());
    else {
      simdjson::dom::parser parser;
      simdjson::dom::object envelope, arguments;
      std::string_view name;
      if (parser.parse(held_).get(envelope) || envelope["name"].get(name) || envelope["args"].get(arguments) ||
          name != name_)
        return failure("the model generated an invalid tool call", ErrorCode::validation);
      delta.calls.push_back({std::string(name), simdjson::minify(arguments)});
      held_.clear();
    }
    channel_ = -1;
    name_.clear();
    return {};
  }

  ChannelIds ids_;
  int32_t channel_;
  std::string name_, held_;
};
}

std::unique_ptr<ReplyParser> channel_parser(ChannelIds ids, std::optional<int32_t> open_channel) {
  return std::make_unique<ChannelParser>(std::move(ids), open_channel);
}
}

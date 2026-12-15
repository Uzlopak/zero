#pragma once
#include "serve/request.hpp"
#include "core/status.hpp"

#include <functional>
#include <memory>
#include <span>

namespace zero::serve {
struct ToolCall { std::string name, arguments; };  // arguments: a JSON object
struct ReplyDelta {
  std::string content, reasoning;
  std::vector<ToolCall> calls;
};
// Splits generated tokens into answer, reasoning and tool calls as they arrive.
class ReplyParser {
 public:
  virtual ~ReplyParser() = default;
  // `piece` is the token's bytes.
  [[nodiscard]] virtual Result<ReplyDelta> push(int32_t token, std::string_view piece) = 0;
  // An intentional token/stop limit may leave a call incomplete; ordinary EOF may not.
  [[nodiscard]] virtual Result<ReplyDelta> finish(bool truncated = false) = 0;
};
// Whether a prompt leaves the model inside its think block: it ends with <think>, or with <think> and one more
// token (Qwen3.5 adds a newline) unless that token closes the block (Qwen4 with thinking off ends <think></think>).
inline bool prompt_ends_in_think(std::span<const int32_t> ids, int32_t think, int32_t close) {
  if (ids.empty()) return false;
  if (ids.back() == think) return true;
  return ids.size() >= 2 && ids[ids.size() - 2] == think && ids.back() != close;
}
// Qwen's text markers: <think> blocks and XML <tool_call> blocks.
std::unique_ptr<ReplyParser> tagged_parser(ToolSchemas, bool starts_in_reasoning);
// Inkling's control-token channels.
struct ChannelIds {
  int32_t model = -1, text = -1, thinking = -1, invoke = -1, end = -1;
  std::function<bool(int32_t)> special;
};
std::unique_ptr<ReplyParser> channel_parser(ChannelIds, std::optional<int32_t> open_channel);
// Passes bytes through unchanged: raw completions.
std::unique_ptr<ReplyParser> raw_parser();
[[nodiscard]] Result<std::unique_ptr<ReplyParser>> constrained_parser(const ApiRequest&);

// Cuts a stream before the first stop string.
class StopFilter {
 public:
  explicit StopFilter(std::vector<std::string> stops) : stops_(std::move(stops)) {}
  std::string push(std::string_view text);
  std::string finish();
  bool stopped() const { return stopped_; }
  // Text is kept back: it may yet turn out to be the start of a stop string.
  bool holding() const { return !held_.empty(); }
 private:
  std::vector<std::string> stops_;
  std::string held_;
  bool stopped_ = false;
};
}

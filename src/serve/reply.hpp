#pragma once
#include "serve/request.hpp"
#include "core/status.hpp"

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
  virtual bool in_reasoning() const { return false; }
  // `piece` is the token's bytes.
  [[nodiscard]] virtual Result<ReplyDelta> push(int32_t token, std::string_view piece) = 0;
  // An intentional token/stop limit may leave a call incomplete; ordinary EOF may not.
  [[nodiscard]] virtual Result<ReplyDelta> finish(bool truncated = false) = 0;
};
// Allow one trailing token such as a newline. With thinking off, Qwen4 ends in <think></think>.
inline bool prompt_ends_in_think(std::span<const int32_t> ids, int32_t think, int32_t close) {
  if (ids.empty()) return false;
  if (ids.back() == think) return true;
  return ids.size() >= 2 && ids[ids.size() - 2] == think && ids.back() != close;
}
// Qwen's text markers: <think> blocks and XML <tool_call> blocks.
std::unique_ptr<ReplyParser> tagged_parser(ToolSchemas, bool starts_in_reasoning, bool parallel_tool_calls = true);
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
  std::string_view matched() const { return matched_; }
  // Text is kept back: it may yet turn out to be the start of a stop string.
  bool holding() const { return !held_.empty(); }
 private:
  std::vector<std::string> stops_;
  std::string held_;
  std::string matched_;
  bool stopped_ = false;
};
}

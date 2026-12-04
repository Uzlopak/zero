#pragma once
#include "status.hpp"
#include "specialization_ids.hpp"

#include <cstddef>
#include <cstdint>
#include <functional>
#include <iosfwd>
#include <optional>
#include <span>
#include <string>
#include <string_view>
#include <vector>

namespace zero {
class ModelRunner;

enum class ChatFinish { stop, limit, context };

struct ChatTurnStats {
  size_t prefill_tokens = 0, decode_tokens = 0, generated = 0;
  double prefill_seconds = 0, decode_seconds = 0;
  ChatFinish finish = ChatFinish::stop;
};

struct ChatControls {
  uint32_t end_message, end_sampling;  // close an answer inside the history
  std::function<bool(int32_t)> is_stop;
  std::function<Result<int32_t>(std::span<const float>)> sample;
  // Optional multi-token step: feeds `token`, which belongs at the runner's
  // position, with up to limit - 1 drafted tokens, and returns the selection
  // after every accepted input. The turn rewinds to the tokens it keeps.
  std::function<Result<std::vector<int32_t>>(uint32_t token, uint32_t limit)> advance{};
  // Optional history hooks: every token the caches consume, in order, and a
  // conversation reset.
  std::function<void(uint32_t token)> observe{};
  std::function<void()> forget{};
};

// Token-level turns on one runner. Its caches hold every token fed so far. The
// answer's unfed tail and closing controls stay pending, so a follow-up turn
// prefills only those and the new message.
class ChatTurns {
 public:
  ChatTurns(ModelRunner& runner, uint32_t context, ChatControls controls);
  // A message that exceeds the remaining context fails as invalid_argument and
  // changes nothing. Later failures never use that code.
  [[nodiscard]] Result<ChatTurnStats> run(std::span<const uint32_t> message, uint32_t max_tokens,
                                         const std::function<Status(int32_t)>& emit);
  [[nodiscard]] Status reset();
  bool empty() const { return !started_; }
  std::span<const uint32_t> pending() const { return pending_; }

 private:
  [[nodiscard]] Status generate(std::span<const float> logits, uint32_t previous, uint32_t max_tokens,
                               const std::function<Status(int32_t)>& emit, ChatTurnStats& stats);
  // The selections that follow `token`: one, or more with controls_.advance.
  [[nodiscard]] Result<std::vector<int32_t>> step(uint32_t token, uint32_t limit);
  // Drops rows the runner fed beyond `position`.
  [[nodiscard]] Status keep(uint32_t position);
  ModelRunner& runner_;
  const uint32_t context_;
  ChatControls controls_;
  std::vector<uint32_t> pending_;
  bool started_ = false;
};

struct ChatOptions {
  std::string gguf;
  std::optional<std::string> request;
  std::string jinja_dir;
  bool apply_template = false;
  std::optional<std::string> system;
  double temperature = 0.7, top_p = 0.9;
  uint32_t seed = 0, max_tokens = 256;
  uint32_t prefill_batch = INKLING_DEFAULT_PREFILL_BATCH;
  bool prefill_fallback = true;
  std::optional<std::string> mtp;  // DSpark speculator weights
  uint32_t mtp_drafts = 2;
  uint32_t mtp_verify_width = INKLING_SMALL_VERIFY_BATCH;
  bool ngram = false;  // draft history n-grams (--ngram-draft)
};
[[nodiscard]] Result<ChatOptions> parse_chat_options(int argc, const char* const* argv);

struct ChatReply {
  ChatTurnStats stats;
  uint32_t position = 0, context = 0;
  std::optional<double> accepted_per_round{};  // accepted drafts, when speculating
  const char* drafter = "mtp";
};
using ChatStream = std::function<Status(std::string_view)>;
struct ChatBackend {
  std::function<Result<ChatReply>(std::string_view, const ChatStream&)> say;
  std::function<Status()> reset;
};
struct ChatTerminal { bool prompt = false, dim = false; };

std::string chat_footer(const ChatReply&, bool dim);
// Replies go to out; the prompt, notices and footers go to info.
[[nodiscard]] Status run_chat_loop(std::istream& in, std::ostream& out, std::ostream& info,
                                  ChatTerminal, const ChatBackend&);
int run_model_chat_cli(int argc, char** argv);

bool run_model_chat_tests();
}

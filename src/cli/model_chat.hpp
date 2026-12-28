#pragma once
#include "cli/context_usage.hpp"
#include "core/status.hpp"

#include <cstddef>
#include <cstdint>
#include <functional>
#include <iosfwd>
#include <optional>
#include <string>
#include <string_view>

namespace zero {
enum class ChatFinish { stop, limit, context };

struct ChatTurnStats {
  size_t prefill_tokens = 0, decode_tokens = 0, generated = 0;
  double prefill_seconds = 0, decode_seconds = 0;
  ChatFinish finish = ChatFinish::stop;
  size_t draft_rounds = 0, drafts_accepted = 0;  // steps that verified drafts, and the drafts they kept
};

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
  std::function<Result<ContextUsage>()> context{};  // empty: no /context
};
struct ChatTerminal { bool prompt = false, dim = false; };

std::string chat_footer(const ChatReply&, bool dim);
// Replies go to out; the prompt, notices and footers go to info.
[[nodiscard]] Status run_chat_loop(std::istream& in, std::ostream& out, std::ostream& info,
                                  ChatTerminal, const ChatBackend&);

bool run_model_chat_tests();
}

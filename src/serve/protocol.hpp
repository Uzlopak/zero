#pragma once
#include "serve/api.hpp"

namespace zero::serve {
bool protocol_path(std::string_view path);
void serve_protocol(const HttpCall&, Responder&, const std::function<void(const HttpCall&, Responder&)>& dispatch);

namespace protocol {
// Compaction input items are shown to the model in the web UI's wording
// (CONTEXT_TEMPLATE in web-ui/apps/chat/src/lib/constants/compaction.constants.ts).
inline constexpr std::string_view compaction_context = "This conversation was compacted. Summary of the earlier exchange:\n\n";
// COMPACTION.DEFAULT_PROMPT from the same file, without its paragraph about
// listing files, searches and commands after the summary: the server appends no list.
inline constexpr std::string_view compaction_instruction =
    R"(Summarize this conversation so it can continue seamlessly in a fresh context, for the assistant that will resume it. If it opens with an earlier summary, carry over everything in it that still holds. Use these sections, leaving out any that would be empty:

## Goal
## Constraints and preferences
## Progress
### Done
### In progress
### Blocked
## Key decisions
## Next steps
## Critical context

Say what was learned from the files that matter and what changed in them. Be brief and concrete. Return ONLY the summary.)";
inline constexpr unsigned compaction_default_tokens = 2048;

// The chat request of POST /v1/responses/compact: the Responses body rendered
// as usual, then one user message with the summary instruction.
[[nodiscard]] Result<std::string> translate_compact(std::string_view body);

// Codex's remote compaction is a /v1/responses request whose last input item is
// {"type":"compaction_trigger"}. It renders like /v1/responses/compact. The value
// says whether the client asked for a stream; empty: no trigger.
[[nodiscard]] std::optional<bool> compaction_trigger(std::string_view body);

// Turns the chat reply into the summary: a response.compaction object, or, for a
// trigger, a response (streamed or not) holding one compaction item.
class CompactionReply final : public Responder {
 public:
  explicit CompactionReply(Responder& target, std::optional<bool> triggered={}) : target_(target),triggered_(triggered) {}
  bool send(int, std::string_view, std::string_view) override;
  bool begin_stream() override { return fail(500, "unexpected stream"); }
  bool event(std::string_view) override { return false; }
  void end_stream() override {}
  bool alive() override { return target_.alive(); }
 private:
  bool fail(int code, std::string_view reason);
  Responder& target_;
  std::optional<bool> triggered_;
};
}
}

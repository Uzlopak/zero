#pragma once
#include "serve/request.hpp"
#include "core/status.hpp"

#include <array>
#include <chrono>
#include <functional>
#include <span>
#include <string>
#include <vector>

namespace zero::serve {
// Drafts verified and accepted: since a model was created, or for one request.
struct Speculation {
  static constexpr size_t positions = 7;  // the most drafts one step verifies
  uint64_t proposed = 0, accepted = 0;
  std::array<uint64_t, positions> proposed_at{}, accepted_at{};  // by draft position, 0 the first draft
};

// The snapshots a model keeps: one where the prompt's last message begins, one before the prompt's last token.
enum class Snapshot : size_t { message, prompt };
inline constexpr size_t snapshot_slots = 2;
// Where a prompt's last message begins, 0 when there is nothing before it worth keeping apart.
using MessageStart = std::function<size_t(std::span<const uint32_t>)>;
// For a template that opens every message, and the reply, with `marker`: the last marker but one.
[[nodiscard]] size_t last_message_start(std::span<const uint32_t> prompt, uint32_t marker);

// One sequence of a loaded model. Tokens are selected by the model itself, on
// the device for real backends.
class ServeModel {
 public:
  virtual ~ServeModel() = default;
  // Sampling for the selections that follow; temperature 0 is greedy.
  [[nodiscard]] virtual Status configure(const SamplingParams&) = 0;
  // Consumes prompt tokens that need no selection; `following` more of the same prompt come after them.
  [[nodiscard]] virtual Status feed(std::span<const uint32_t>, size_t following) = 0;
  // Consumes the tokens and returns the one selected after the last.
  [[nodiscard]] virtual Result<int32_t> select(std::span<const uint32_t>) = 0;
  // Keeps the first `position` tokens; 0 starts over. May refuse other values.
  [[nodiscard]] virtual Status rewind(uint32_t position) = 0;
  // Prompt tokens fed between checks that the reply is still wanted.
  virtual size_t prefill_chunk() const { return 256; }
  // Drafting: the most tokens one step can feed beyond its first (0: none).
  virtual uint32_t draft_width() const { return 0; }
  // Feeds `pending` and returns the following tokens, selected as configured; every input it
  // consumed is `pending` and all but the last returned token.
  [[nodiscard]] virtual Result<std::vector<uint32_t>> draft(uint32_t pending);
  // A model that cannot rewind keeps copies of its state: snapshot() takes one into its slot as the sequence stands,
  // and restore_snapshot() returns to the longest whose tokens are a proper prefix of `input` (the number of tokens,
  // 0: nothing restored and the state is untouched). A model without snapshots keeps these.
  [[nodiscard]] virtual Status snapshot(Snapshot) { return {}; }
  // Drafts verified and accepted since the model was created (0 for a model that does not draft).
  virtual Speculation speculation() const { return {}; }
  [[nodiscard]] virtual Result<size_t> restore_snapshot(std::span<const uint32_t>) { return size_t(0); }
  // The prompt cache: the sequence state saved to a file, and restored from it when its tokens are a proper prefix
  // of `input` (the number restored, 0 for none). Models that cannot do either keep these.
  [[nodiscard]] virtual Result<size_t> load_state(const std::string&, std::span<const uint32_t>) { return size_t(0); }
  [[nodiscard]] virtual Status save_state(const std::string&) { return {}; }
};

// --prompt-cache FILE (empty: none); `all` saves the sequence after every reply, else only save() does.
struct PromptCache {
  std::string file;
  bool all = false;
};

enum class Finish { stop, length };
// How a request began: no state, a prompt extending the sequence (or a rewind), a snapshot, the prompt cache file, or a
// state that could not step back and was read again from the start.
enum class Start { fresh, extended, snapshot, file, reset };
struct Generation {
  uint32_t prompt_tokens = 0, cached_tokens = 0, completion_tokens = 0;
  Finish finish = Finish::stop;
  bool interrupted = false;  // abandoned while the prompt was being processed
  double prompt_ms = 0, predicted_ms = 0;  // reading the prompt up to the first token; the tokens after it
  Speculation drafts;  // this request's
  Start start = Start::fresh;
  bool snapshot_taken = false;  // the prompt left a snapshot
};
// Returns false to end the reply early.
using TokenSink = std::function<Result<bool>(int32_t)>;

// Runs requests on one model, keeping the longest prefix it can reuse.
class Session {
 public:
  Session(ServeModel& model, uint32_t context, std::function<bool(int32_t)> is_stop, PromptCache cache = {},
          MessageStart message_start = {})
      : model_(model), context_(context), is_stop_(std::move(is_stop)), cache_(std::move(cache)),
        message_start_(std::move(message_start)) {}
  // Writes the model's sequence to the prompt cache file; nothing without one or before a request.
  [[nodiscard]] Status save();
  // `wanted`, when given, is asked before each prompt chunk.
  [[nodiscard]] Result<Generation> run(std::span<const uint32_t> prompt, const SamplingParams&, const TokenSink&,
                                       const std::function<bool()>& wanted = {});
  uint32_t context() const { return context_; }
 private:
  [[nodiscard]] Result<Generation> generate(std::span<const uint32_t>, const SamplingParams&, const TokenSink&,
                                            const std::function<bool()>& wanted);
  ServeModel& model_;
  const uint32_t context_;
  std::function<bool(int32_t)> is_stop_;
  PromptCache cache_;
  MessageStart message_start_;
  bool restore_tried_ = false;  // the file is read for the first request only
  std::chrono::steady_clock::time_point first_token_{};  // when the running request selected its first token
  std::vector<uint32_t> consumed_;  // the tokens the model's state holds
  bool dirty_ = false;
};
}

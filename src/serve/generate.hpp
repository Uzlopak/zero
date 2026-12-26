#pragma once
#include "runner/growth_guard.hpp"
#include "runner/growth_trace.hpp"
#include "runner/decode_batch.hpp"
#include "runner/checkpoint_retention.hpp"
#include "runner/restore_selector.hpp"
#include "serve/request.hpp"
#include "core/status.hpp"
#include "core/grammar.hpp"

#include <array>
#include <chrono>
#include <cstddef>
#include <functional>
#include <memory>
#include <optional>
#include <span>
#include <string>
#include <vector>

namespace zero::serve {
class ServeModel;
class SlotFile;
struct PrefillFlight;
struct ModelStep { ServeModel* model;uint32_t token,maximum;bool drafts; };
// Drafts verified and accepted: since a model was created, or for one request.
struct Speculation {
  static constexpr size_t positions = 7;  // the most drafts one step verifies
  uint64_t proposed = 0, accepted = 0;
  std::array<uint64_t, positions> proposed_at{}, accepted_at{};  // by draft position, 0 the first draft
  std::optional<float> mtp_threshold;  // state at the snapshot, never a counter delta
};

// Where each message of a prompt begins, ascending, and where its conversation begins: the start of the first
// message after the leading system messages (system prompt and tools), 0 when the prompt has none.
struct PromptMessages {
  std::vector<size_t> starts;
  size_t conversation_start = 0;
};
using MessageStarts = std::function<PromptMessages(std::span<const uint32_t>)>;
// For a template that opens every message, and the reply, with `marker`: the markers' positions.
[[nodiscard]] std::vector<size_t> message_starts(std::span<const uint32_t> prompt, uint32_t marker);
// The start of the first message after the leading run of messages whose role (the tokens right after the
// message's opening marker) is one of `leading_roles`, such as system and developer. 0 when the prompt does not
// open with such a message or nothing follows the run.
[[nodiscard]] size_t conversation_start(std::span<const uint32_t> prompt, std::span<const size_t> starts,
                                        std::span<const std::vector<uint32_t>> leading_roles);
// Where reading a prompt is split so that the state is kept: where its last message begins (the last start but one, the
// last being the reply's), rounded down to a multiple of 8, so no piece needs single tokens; 0 for none, also below
// 256 tokens. Nowhere else: a short piece costs as much as reading hundreds of tokens. A read resumed there is split,
// and so computed, as a cold read of the same prompt is.
[[nodiscard]] size_t message_place(std::span<const size_t> starts);

// What a model keeps of its checkpoints.
struct CheckpointUse {
  size_t count = 0, bytes = 0;
  std::optional<size_t> pooled_bytes={};
};

// One sequence of a loaded model. Tokens are selected by the model itself, on
// the device for real backends.
class ServeModel {
 public:
  virtual ~ServeModel() = default;
  // A non-null group identifies runners sharing one compatible RAM registry.
  virtual const void* prefill_group() const { return nullptr; }
  // Idle slot only. A forecast must leave scheduling and cache recency unchanged.
  [[nodiscard]] virtual Result<std::optional<GrowthTrace>> predict_growth(std::span<const uint32_t>) const {
    return std::nullopt;
  }
  virtual void bind_growth(GrowthGuard*) {}
  virtual bool reclaim_growth() { return false; }
  [[nodiscard]] virtual Result<size_t> trim_idle() { return 0; }
  virtual void observe_growth(GrowthTrace*) {}
  [[nodiscard]] virtual Status set_vision(const VisionPrompt&) { return failure("this model does not support images",ErrorCode::unsupported); }
  // Per-slot recurrent backup for a visual prompt. Never use a token-only cache for this.
  [[nodiscard]] virtual Result<bool> keep_vision() { return false; }
  [[nodiscard]] virtual Status restore_vision(size_t) { return failure("no visual prompt backup"); }
  virtual std::span<const TokenProbability> probabilities(uint32_t) const { return {}; }
  [[nodiscard]] virtual Status force_token(std::optional<uint32_t>) {
    return failure("this model cannot force a closing token",ErrorCode::unsupported);
  }
  // Sampling for the selections that follow; temperature 0 is greedy.
  [[nodiscard]] virtual Status configure(const SamplingParams&) = 0;
  // Configuration is uploaded before generation; no CPU matcher runs per token.
  [[nodiscard]] virtual Status constrain(const ByteGrammar* program) {
    if (program) return failure("this backend does not support GPU generation constraints", ErrorCode::unsupported);
    return {};
  }
  // Consumes prompt tokens that need no selection; `following` more of the same prompt come after them, or SIZE_MAX
  // for tokens before the last message, which are not part of the prompt's tail however short the rest is.
  [[nodiscard]] virtual Status feed(std::span<const uint32_t>, size_t following) = 0;
  // A backend with private activation storage can yield between layers. False
  // declines the entire call without consuming tokens or invoking the callback.
  [[nodiscard]] virtual Result<bool> feed_layers(std::span<const uint32_t>,size_t,
                                                 const std::function<void()>&) { return false; }
  // Both spans have a following token. False leaves both slots untouched.
  [[nodiscard]] virtual Result<bool> feed_pair(ServeModel&,std::span<const uint32_t>,
                                               std::span<const uint32_t>) { return false; }
  // A scheduler may yield inside one logical feed. The caller retains
  // checkpoint placement and can observe cancellation after each piece.
  [[nodiscard]] virtual Result<size_t> feed_piece(std::span<const uint32_t> input,size_t following,
                                                 size_t limit=SIZE_MAX) {
    const auto count=std::min(input.size(),limit);
    const auto tail=input.size()-count;
    if (!count || (following!=SIZE_MAX && following>SIZE_MAX-tail)) return failure("invalid prefill piece");
    ZERO_CHECK(feed(input.first(count),following==SIZE_MAX?SIZE_MAX:following+tail));
    return count;
  }
  // Consumes the tokens and returns the one selected after the last.
  [[nodiscard]] virtual Result<int32_t> select(std::span<const uint32_t>) = 0;
  // Keeps the first `position` tokens; 0 starts over. May refuse other values.
  [[nodiscard]] virtual Status rewind(uint32_t position) = 0;
  // Prompt tokens fed between checks that the reply is still wanted.
  virtual size_t prefill_chunk() const { return 256; }
  // How many of the next `count` prompt tokens to feed at once: more than a chunk where the backend reads that faster.
  virtual size_t prefill_piece(size_t count) const { return std::min(count,prefill_chunk()); }
  // Drafting: the most tokens one step can feed beyond its first (0: none).
  virtual uint32_t draft_width() const { return 0; }
  // Feeds `pending` and returns the following tokens, selected as configured; every input it
  // consumed is `pending` and all but the last returned token.
  [[nodiscard]] virtual Result<std::vector<uint32_t>> draft(uint32_t pending);
  [[nodiscard]] virtual Result<std::vector<uint32_t>> draft(uint32_t pending,uint32_t maximum);
  virtual const void* batch_group() const { return nullptr; }
  // Diagnostic harnesses enable timestamps only while holding the GPU turn.
  virtual void enable_profile(bool) {}
  [[nodiscard]] virtual Result<DecodeBatch> batch(std::span<const ModelStep>) {
    return failure("this backend does not support joint decoding",ErrorCode::unsupported);
  }
  // A model that cannot rewind keeps checkpoints of its state: checkpoint() takes one as the sequence stands (`end`:
  // before the last token of a prompt, replaced by a later one of the same sequence), and restore_checkpoint()
  // returns to the longest whose tokens are a proper prefix of `input` and more than `beyond` (the number of tokens,
  // 0: nothing restored and the state is untouched). A model without them keeps these.
  [[nodiscard]] virtual Status checkpoint(bool end) { (void)end; return {}; }
  [[nodiscard]] virtual Status checkpoint_at(bool end,CheckpointRetention) { return checkpoint(end); }
  // Idle owner only. A missing value keeps the backend's original routing.
  // Never schedule work, touch files or update cache recency in this probe.
  virtual size_t shared_checkpoint(SharedCheckpointProbe&) const { return 0; }
  virtual std::optional<size_t> local_checkpoint(std::span<const uint32_t>) const { return {}; }
  // Drafts verified and accepted since the model was created (0 for a model that does not draft).
  virtual Speculation speculation() const { return {}; }
  [[nodiscard]] virtual Result<size_t> restore_checkpoint(std::span<const uint32_t>, size_t beyond) {
    (void)beyond;
    return size_t(0);
  }
  [[nodiscard]] virtual Result<size_t> restore_routed(std::span<const uint32_t> input,size_t beyond,
                                                       const RestoreSelector&) {
    return restore_checkpoint(input,beyond);
  }
  virtual CheckpointUse checkpoint_use() const { return {}; }
  // The prompt cache: the sequence state saved to a file, and restored from it when its tokens are a proper prefix
  // of `input` (the number restored, 0 for none). Models that cannot do either keep these.
  [[nodiscard]] virtual Result<size_t> load_state(const std::string&, std::span<const uint32_t>) { return size_t(0); }
  [[nodiscard]] virtual Status save_state(const std::string&) { return {}; }
  // After a reply: starts writing the sequence's newest checkpoint to the disk cache, if it has one.
  [[nodiscard]] virtual Status write_through() { return {}; }
};

enum class TurnParking { off, eager, displace, spare };

// --prompt-cache FILE (empty: none); `all` saves the sequence after every reply, else only save() does.
struct PromptCache {
  std::string file;
  bool all = false;
  bool observed_forks = false;  // Also keep a missing branch boundary reached during replay.
  bool turn_ends=false, near_tail=false;
  size_t interval=0, path_cap=0;
  bool start_prompt=false;  // --start-prompt-cache: keep a checkpoint at the conversation start (an anchor)
  bool share_prefill=true;
  size_t prefill_wait_ms=120000;
  size_t growth_window=0;
  size_t contended_prefill=0;
  TurnParking parking=TurnParking::off;
};

enum class Finish { stop, length };
// How a request began: no state, a prompt extending the sequence (or a rewind), a snapshot, the prompt cache file, or a
// state that could not step back and was read again from the start.
enum class Start { fresh, extended, snapshot, file, reset };
struct Generation {
  uint32_t prompt_tokens = 0, cached_tokens = 0, completion_tokens = 0;
  Finish finish = Finish::stop;
  bool interrupted = false;  // abandoned during prompt processing or generation
  double prompt_ms = 0, predicted_ms = 0;  // reading the prompt up to the first token; the tokens after it
  Speculation drafts;  // this request's
  Start start = Start::fresh;
  bool snapshot_taken = false;  // the prompt left a checkpoint
  size_t checkpoints = 0, checkpoint_bytes = 0;  // what the model keeps after the request
  uint32_t decode_passes=0;
};
// Returns false to end the reply early.
using TokenSink = std::function<Result<bool>(int32_t)>;

// Completed prompt positions include the cached prefix. A false return cancels before further work.
using PromptProgress = std::function<bool(const Generation&, uint32_t)>;

// Runs requests on one model, keeping the longest prefix it can reuse.
class Session {
 public:
  Session(ServeModel& model, uint32_t context, std::function<bool(int32_t)> is_stop, PromptCache cache = {},
          MessageStarts message_starts = {})
      : model_(model), context_(context), is_stop_(std::move(is_stop)), cache_(std::move(cache)),
        message_starts_(std::move(message_starts)) {}
  // Writes the model's sequence to the prompt cache file; nothing without one or before a request.
  [[nodiscard]] Status save();
  [[nodiscard]] Result<size_t> save_slot(const std::string& path);
  [[nodiscard]] Result<size_t> erase_slot();
  [[nodiscard]] Status complete_turn(std::string_view session_id,const Generation& result);
  [[nodiscard]] Status write_through() { return model_.write_through(); }
  bool continues(std::string_view session_id,size_t matched,size_t prompt) const {
    return !session_id.empty() && matched && matched==consumed_.size() && matched<prompt &&
           session_id==session_id_;
  }
  void prefill_flight(PrefillFlight* flight) { flight_=flight; }
  bool can_share_prefill() const { return !pending_ && !visual_ && !cold_start_ && cache_.file.empty(); }
  void restore_slot(std::shared_ptr<const SlotFile> file) { pending_=std::move(file); }
  size_t restore_match(std::span<const uint32_t> prompt) const;
  struct Boundaries { size_t live,local,shared; };
  std::optional<Boundaries> boundaries(std::span<const uint32_t> prompt,size_t matched,
                                        SharedCheckpointProbe& shared) const {
    if (visual_ || cold_start_) return Boundaries{};
    if (!cache_.file.empty() && !restore_tried_ && (dirty_ || consumed_.empty())) return {};
    const auto local=model_.local_checkpoint(prompt);
    if (!local) return {};
    const auto live=!dirty_ && matched==consumed_.size() && matched<prompt.size()?matched:0;
    return Boundaries{live,*local,model_.shared_checkpoint(shared)};
  }
  // `wanted`, when given, is asked before each prompt chunk.
  [[nodiscard]] Result<Generation> run(std::span<const uint32_t> prompt, const SamplingParams&, const TokenSink&,
                                       const std::function<bool()>& wanted = {}, const PromptProgress& progress = {},
                                       const std::function<bool()>& in_reasoning = {},std::shared_ptr<const VisionPrompt> vision={});
  std::span<const TokenProbability> probabilities() const { return model_.probabilities(output_row_); }
  uint32_t context() const { return context_; }
  size_t prefix_match(std::span<const uint32_t> prompt,const VisionIdentity* image=nullptr) const {
    if (dirty_ || bool(image)!=visual_.has_value()) return 0;
    if (image && (!image->images || image->images->empty() || *visual_!=*image)) return 0;
    size_t n=0;
    while (n<consumed_.size()&&n<prompt.size()&&consumed_[n]==prompt[n])++n;
    if (!image || (n==consumed_.size() && n<prompt.size())) return n;
    return visual_end_<=n && visual_end_<prompt.size()?visual_end_:0;
  }
 private:
  [[nodiscard]] Status park_turn();
  [[nodiscard]] Result<Generation> generate(std::span<const uint32_t>, const SamplingParams&, const TokenSink&,
                                            const std::function<bool()>& wanted, const PromptProgress& progress,
                                            const std::function<bool()>& in_reasoning,bool vision);
  uint32_t output_row_=0;
  ServeModel& model_;
  const uint32_t context_;
  std::function<bool(int32_t)> is_stop_;
  PromptCache cache_;
  PrefillFlight* flight_=nullptr;  // Owned by the current slot lease.
  MessageStarts message_starts_;
  bool restore_tried_ = false;  // the file is read for the first request only
  bool cold_start_=false;
  std::shared_ptr<const SlotFile> pending_;
  std::chrono::steady_clock::time_point first_token_{};  // when the running request selected its first token
  std::vector<uint32_t> consumed_;  // the tokens the model's state holds
  std::string session_id_;  // Only a tie-breaker after verifying the live prefix.
  std::optional<VisionIdentity> visual_;
  size_t visual_end_=0;
  bool dirty_ = false;
};
}

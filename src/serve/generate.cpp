#include "serve/generate.hpp"

#include <algorithm>
#include <iostream>

namespace zero::serve {
namespace {
// Prompts at least this long (tokens read this request) leave a snapshot; so does a last message with this much
// before it.
constexpr size_t snapshot_prompt = 256;
}

size_t last_message_start(std::span<const uint32_t> prompt, uint32_t marker) {
  bool reply_seen = false;
  for (size_t at = prompt.size(); at-- > 0;) {
    if (prompt[at] != marker) continue;
    if (reply_seen) return at;
    reply_seen = true;
  }
  return 0;
}

Result<std::vector<uint32_t>> ServeModel::draft(uint32_t) { return failure("this model does not draft"); }

Result<Generation> Session::generate(std::span<const uint32_t> prompt, const SamplingParams& params,
                                     const TokenSink& emit, const std::function<bool()>& wanted) {
  if (dirty_) {
    ZERO_CHECK(model_.rewind(0));
    consumed_.clear();
    dirty_ = false;
  }
  Start start = consumed_.empty() ? Start::fresh : Start::extended;
  if (!cache_.file.empty() && !restore_tried_ && consumed_.empty()) {
    restore_tried_ = true;
    ZERO_ASSIGN(restored, model_.load_state(cache_.file, prompt));
    if (restored) start = Start::file;
    consumed_.assign(prompt.begin(), prompt.begin() + std::ptrdiff_t(restored));
  }
  // At least one token is fed again so that the model selects the next.
  const auto mismatch = std::ranges::mismatch(consumed_, prompt);
  size_t common = std::min(size_t(mismatch.in1 - consumed_.begin()), prompt.size() - 1);
  if (common < consumed_.size()) {
    if (!common || !model_.rewind(uint32_t(common))) {
      // The state cannot step back: resume from the snapshot of an earlier prompt when this one continues it.
      size_t resumed = 0;
      if (common) {
        ZERO_ASSIGN(restored, model_.restore_snapshot(prompt));
        resumed = restored;
      }
      if (resumed) {
        common = resumed;
        start = Start::snapshot;
        consumed_.assign(prompt.begin(), prompt.begin() + std::ptrdiff_t(common));
      } else {
        common = 0;
        ZERO_CHECK(model_.rewind(0));
        start = Start::reset;
      }
    }
    consumed_.resize(common);
  }
  Generation result;
  result.prompt_tokens = uint32_t(prompt.size());
  result.cached_tokens = uint32_t(common);
  result.start = start;
  const auto rest = prompt.subspan(common);
  const size_t chunk = std::max<size_t>(1, model_.prefill_chunk());
  ZERO_CHECK(model_.configure(params));
  // Where the last message begins, the state is kept too: an edited or replaced last message goes on from there.
  // A state already past it cannot take it; then the one taken on the way there, if any, still holds.
  const size_t mark = message_start_ ? message_start_(prompt) : 0;
  const bool checkpoint = mark >= snapshot_prompt && mark > common && mark < prompt.size();
  int32_t token = -1;
  for (auto left = rest; !left.empty();) {
    if (wanted && !wanted()) {
      result.interrupted = true;
      return result;
    }
    const size_t at = prompt.size() - left.size();
    size_t take = std::min(left.size(), chunk);
    if (checkpoint && at < mark) take = std::min(take, mark - at);  // a chunk ends at the mark
    const auto part = left.first(take);
    left = left.subspan(part.size());
    if (left.empty()) {
      auto last = part;
      if (rest.size() >= snapshot_prompt) {
        // A long prompt keeps its state before the last token, so a repeat or a branch need not read it again.
        if (part.size() > 1) {
          ZERO_CHECK(model_.feed(part.first(part.size() - 1), 1));
          consumed_.insert(consumed_.end(), part.begin(), part.end() - 1);
          last = part.last(1);
        }
        ZERO_CHECK(model_.snapshot(Snapshot::prompt));
        result.snapshot_taken = true;
      }
      ZERO_ASSIGN(selected, model_.select(last));
      token = selected;
      first_token_ = std::chrono::steady_clock::now();
      consumed_.insert(consumed_.end(), last.begin(), last.end());
    } else {
      ZERO_CHECK(model_.feed(part, left.size()));
      consumed_.insert(consumed_.end(), part.begin(), part.end());
      if (checkpoint && at + part.size() == mark) {
        ZERO_CHECK(model_.snapshot(Snapshot::message));
        result.snapshot_taken = true;
      }
    }
  }
  std::vector<uint32_t> drafted;
  size_t next = 0;
  while (!is_stop_(token)) {
    ZERO_ASSIGN(more, emit(token));
    ++result.completion_tokens;
    if (!more) return result;
    if (result.completion_tokens == params.max_tokens || consumed_.size() >= context_) {
      result.finish = Finish::length;
      return result;
    }
    if (next == drafted.size()) {
      next = 0;
      const auto width = model_.draft_width();
      consumed_.push_back(uint32_t(token));
      if (width && context_ - consumed_.size() > width) {
        ZERO_ASSIGN(selected, model_.draft(uint32_t(token)));
        if (selected.empty()) return failure("a draft step selected no token", ErrorCode::internal);
        consumed_.insert(consumed_.end(), selected.begin(), selected.end() - 1);
        drafted = std::move(selected);
      } else {
        const auto input = uint32_t(token);
        ZERO_ASSIGN(selected, model_.select({&input, 1}));
        drafted.assign(1, uint32_t(selected));
      }
    }
    token = int32_t(drafted[next++]);
  }
  return result;
}

Status Session::save() {
  if (cache_.file.empty() || consumed_.empty() || dirty_) return {};
  return model_.save_state(cache_.file);
}

Result<Generation> Session::run(std::span<const uint32_t> prompt, const SamplingParams& params, const TokenSink& emit,
                                const std::function<bool()>& wanted) {
  if (prompt.empty() || prompt.size() >= context_) return failure("the prompt does not fit the context");
  const auto start = std::chrono::steady_clock::now();
  first_token_ = {};
  const auto drafts = model_.speculation();
  auto result = generate(prompt, params, emit, wanted);
  const auto end = std::chrono::steady_clock::now();
  if (result) {
    const auto first = first_token_ == std::chrono::steady_clock::time_point{} ? end : first_token_;
    result->prompt_ms = std::chrono::duration<double, std::milli>(first - start).count();
    result->predicted_ms = std::chrono::duration<double, std::milli>(end - first).count();
    const auto after = model_.speculation();
    result->drafts = after;
    result->drafts.proposed -= drafts.proposed;
    result->drafts.accepted -= drafts.accepted;
    for (size_t i = 0; i < Speculation::positions; ++i) {
      result->drafts.proposed_at[i] -= drafts.proposed_at[i];
      result->drafts.accepted_at[i] -= drafts.accepted_at[i];
    }
  }
  // After a failure the model's state is unknown: start over next time.
  if (!result) dirty_ = true;
  else if (cache_.all && !result->interrupted) {
    if (const Status saved = save(); !saved) std::cerr << "prompt cache: not saved: " << saved.error().message << std::endl;
  }
  return result;
}
}

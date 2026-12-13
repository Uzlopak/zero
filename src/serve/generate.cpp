#include "serve/generate.hpp"

#include <algorithm>
#include <iostream>

namespace zero::serve {
namespace {
// Prompts at least this long (tokens read this request) keep the state before their last token.
constexpr size_t snapshot_prompt = 256;
// Checkpoint places: none below the first, this far apart at least between messages and at most anywhere.
constexpr size_t first_place = 256, place_spacing = 1024, place_period = 8192;
constexpr size_t rounded(size_t at) { return at & ~size_t(7); }
// Where the last message begins: the last start is the reply's opening.
size_t last_message(std::span<const size_t> starts) { return starts.size() < 2 ? 0 : starts[starts.size() - 2]; }
}

std::vector<size_t> message_starts(std::span<const uint32_t> prompt, uint32_t marker) {
  std::vector<size_t> starts;
  for (size_t at = 0; at < prompt.size(); ++at)
    if (prompt[at] == marker) starts.push_back(at);
  return starts;
}

std::vector<size_t> checkpoint_positions(std::span<const size_t> starts, size_t size) {
  std::vector<size_t> places;
  size_t previous = 0;
  const auto keep = [&](size_t at) {
    places.push_back(at);
    previous = at;
  };
  for (const size_t start : starts) {
    while (start > previous + place_period) keep(previous + place_period);
    if (start >= previous + place_spacing) keep(rounded(start));
  }
  while (size > previous + place_period + 1) keep(previous + place_period);
  if (const size_t last = rounded(last_message(starts)); last >= first_place) places.push_back(last);
  std::ranges::sort(places);
  places.erase(std::ranges::unique(places).begin(), places.end());
  return places;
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
  // The state is usable up to `common` when the prompt extends it or the model can step back to there.
  const bool usable = common == consumed_.size() || (common && model_.rewind(uint32_t(common)));
  // A checkpoint past that saves more: the recurrent state cannot step back.
  ZERO_ASSIGN(restored, model_.restore_checkpoint(prompt, usable ? common : 0));
  if (restored) {
    common = restored;
    start = Start::snapshot;
    consumed_.assign(prompt.begin(), prompt.begin() + std::ptrdiff_t(common));
  } else if (!usable) {
    common = 0;
    ZERO_CHECK(model_.rewind(0));
    start = Start::reset;
    consumed_.clear();
  } else consumed_.resize(common);
  Generation result;
  result.prompt_tokens = uint32_t(prompt.size());
  result.cached_tokens = uint32_t(common);
  result.start = start;
  const auto rest = prompt.subspan(common);
  const size_t chunk = std::max<size_t>(1, model_.prefill_chunk());
  ZERO_CHECK(model_.configure(params));
  const auto starts = message_starts_ ? message_starts_(prompt) : std::vector<size_t>{};
  auto places = checkpoint_positions(starts, prompt.size());
  std::erase_if(places, [&](size_t at) { return at <= common; });
  // Where the last message begins, the state is kept so that an edited or replaced last message goes on from there.
  // When a continued sequence already passed the rounded place, it is kept at the message's start itself. One resumed
  // at that place is not: a cold read is not split at the start.
  if (const size_t last = last_message(starts); last >= first_place && rounded(last) <= common && last >= common &&
      !(restored && common == rounded(last))) {
    if (last > common) places.insert(std::ranges::lower_bound(places, last), last);
    else if (!restored) {
      ZERO_CHECK(model_.checkpoint(false));
      result.snapshot_taken = true;
    }
  }
  // Where the last message begins, rounded; 0 when no checkpoint is kept there.
  const size_t tail_from = rounded(last_message(starts)) >= first_place ? rounded(last_message(starts)) : 0;
  int32_t token = -1;
  auto place = places.begin();
  for (size_t at = common; at < prompt.size();) {
    if (wanted && !wanted()) {
      result.interrupted = true;
      return result;
    }
    size_t take = std::min(prompt.size() - at, chunk);
    // The last token goes alone, so that a later read of this prompt is split there the same way.
    if (at + 1 < prompt.size()) take = std::min(take, prompt.size() - 1 - at);
    if (place != places.end()) take = std::min(take, *place - at);
    const auto part = prompt.subspan(at, take);
    at += take;
    if (at == prompt.size()) {
      // A long prompt keeps its state before the last token, so a repeat or a branch need not read it again.
      if (rest.size() >= snapshot_prompt) {
        ZERO_CHECK(model_.checkpoint(true));
        result.snapshot_taken = true;
      }
      ZERO_ASSIGN(selected, model_.select(part));
      token = selected;
      first_token_ = std::chrono::steady_clock::now();
      consumed_.insert(consumed_.end(), part.begin(), part.end());
    } else {
      ZERO_CHECK(model_.feed(part, at <= tail_from ? SIZE_MAX : prompt.size() - at));
      consumed_.insert(consumed_.end(), part.begin(), part.end());
      if (place != places.end() && at == *place) {
        ZERO_CHECK(model_.checkpoint(false));
        result.snapshot_taken = true;
        ++place;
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
    const auto kept = model_.checkpoint_use();
    result->checkpoints = kept.count;
    result->checkpoint_bytes = kept.bytes;
  }
  // After a failure the model's state is unknown: start over next time.
  if (!result) dirty_ = true;
  else if (cache_.all && !result->interrupted) {
    if (const Status saved = save(); !saved) std::cerr << "prompt cache: not saved: " << saved.error().message << std::endl;
  }
  return result;
}
}

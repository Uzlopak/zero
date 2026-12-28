#include "serve/session_trace.hpp"
#include "serve/generate.hpp"
#include "serve/prefill_flight.hpp"
#include "serve/checkpoint_placement.hpp"
#include "serve/slot_control.hpp"

#include <algorithm>
#include <iostream>

namespace zero::serve {
namespace {
// Prompts at least this long (tokens read this request) keep the state before their last token.
constexpr size_t snapshot_prompt = 256;
// No checkpoint below the first place; a long read keeps one after the piece that passes this many tokens.
constexpr size_t first_place = 256, place_period = 8192;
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

size_t conversation_start(std::span<const uint32_t> prompt, std::span<const size_t> starts,
                          std::span<const std::vector<uint32_t>> leading_roles) {
  // The last start is the reply's opening; only the messages before it can lead.
  const size_t messages = starts.empty() ? 0 : starts.size() - 1;
  const auto leading = [&](size_t at) {
    if (at >= prompt.size()) return false;
    const auto rest = prompt.subspan(at + 1);
    return std::ranges::any_of(leading_roles, [&](const std::vector<uint32_t>& role) {
      return !role.empty() && rest.size() >= role.size() && std::ranges::equal(rest.first(role.size()), role);
    });
  };
  size_t run = 0;
  while (run < messages && leading(starts[run])) ++run;
  if (!run || run == messages || starts[run] >= prompt.size()) return 0;
  return starts[run];
}

size_t message_place(std::span<const size_t> starts) {
  const size_t at = rounded(last_message(starts));
  return at >= first_place ? at : 0;
}

Result<std::vector<uint32_t>> ServeModel::draft(uint32_t) { return failure("this model does not draft"); }
Result<std::vector<uint32_t>> ServeModel::draft(uint32_t pending,uint32_t maximum) {
  if (!maximum) {
    ZERO_ASSIGN(token,select({&pending,1}));return std::vector<uint32_t>{uint32_t(token)};
  }
  if (maximum>=draft_width())return draft(pending);
  return failure("this backend does not support a per-step draft limit",ErrorCode::unsupported);
}

Result<Generation> Session::generate(std::span<const uint32_t> prompt, const SamplingParams& params,
                                     const TokenSink& emit, const std::function<bool()>& wanted, const PromptProgress& progress,
                                     const std::function<bool()>& in_reasoning,bool vision) {
  const bool completed=!session_id_.empty() && !pending_ && !dirty_;
  session_id_.clear();
  if (dirty_) {
    ZERO_CHECK(model_.rewind(0));
    consumed_.clear();
    dirty_ = false;
  }
  Start start = consumed_.empty() ? Start::fresh : Start::extended;
  bool automatic=!std::exchange(cold_start_,false) && !vision;
  if (!vision && restore_match(prompt)) {
    // Keep the descriptor open through load_state. A file with an incompatible identity or checksum is a cold miss.
    const auto file=std::exchange(pending_,{});
    restore_tried_=true;
    automatic=false;
    ZERO_ASSIGN(loaded,model_.load_state(file->path(),prompt));
    if (loaded>=prompt.size()) return failure("invalid slot prefix",ErrorCode::internal);
    if (!loaded) ZERO_CHECK(model_.rewind(0));
    consumed_.assign(prompt.begin(),prompt.begin()+std::ptrdiff_t(loaded));
    start=loaded?Start::file:Start::fresh;
  }
  if (!vision && !cache_.file.empty() && !restore_tried_ && consumed_.empty()) {
    restore_tried_ = true;
    ZERO_ASSIGN(restored, model_.load_state(cache_.file, prompt));
    if (restored >= prompt.size()) return failure("cached state must be a proper prompt prefix", ErrorCode::internal);
    if (restored) start = Start::file;
    consumed_.assign(prompt.begin(), prompt.begin() + std::ptrdiff_t(restored));
  }
  // At least one token is fed again so that the model selects the next.
  const auto mismatch = std::ranges::mismatch(consumed_, prompt);
  const size_t matched=size_t(mismatch.in1-consumed_.begin());
  const bool diverged=matched<consumed_.size() && matched<prompt.size()-1;
  size_t common = std::min(matched, prompt.size() - 1);
  // Save the old recurrent state before any rewind or restore can replace it.
  if (automatic && completed && common<consumed_.size() &&
      (cache_.parking==TurnParking::displace || cache_.parking==TurnParking::spare))
    ZERO_CHECK(park_turn());
  // The state is usable up to `common` when the prompt extends it or the model can step back to there.
  const bool usable = common == consumed_.size() || (common && model_.rewind(uint32_t(common)));
  // A checkpoint past that saves more: the recurrent state cannot step back.
  const size_t beyond = usable ? common : 0;
  ZERO_ASSIGN(restored, automatic?model_.restore_checkpoint(prompt,beyond):Result<size_t>(0));
  if (restored && (restored >= prompt.size() || restored <= beyond))
    return failure("checkpoint must be a proper prompt prefix beyond the usable state", ErrorCode::internal);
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
  if(auto* trace=CacheTrace::current) {
    trace->matching_kv=std::max(matched,common);
    trace->restored=CacheTrace::Clock::now();
  }
  if (progress && !progress(result, result.cached_tokens)) {
    result.interrupted = true;
    return result;
  }
  auto* flight=flight_;
  if (flight && (!automatic || common || !std::ranges::equal(flight->tokens,prompt))) {
    flight->finish();
    flight=nullptr;
  }
  size_t snapshot_from=common;
  ZERO_CHECK(model_.configure(params));
  const auto messages = !vision && message_starts_ ? message_starts_(prompt) : PromptMessages{};
  const auto& starts = messages.starts;
  const size_t mark = message_place(starts);
  if(auto* trace=CacheTrace::current) {
    trace->message_start=last_message(starts);
    trace->conversation_start=messages.conversation_start;
  }
  // Where the last message begins, the state is kept so that an edited or replaced last message goes on from there.
  // The piece is split there, unless a continued sequence already passed the rounded place: then it is kept at the
  // message's start itself. One resumed at the place is not: a cold read is not split at the start.
  const auto capture=[&](bool end,bool fork=false,bool optional=false,bool anchor=false) {
    if (!fork && !optional && !anchor && !cache_.interval && !cache_.path_cap) return model_.checkpoint(end);
    return model_.checkpoint_at(end,{fork,optional,anchor,cache_.interval,cache_.path_cap});
  };
  size_t split = mark > common ? mark : 0;
  if (const size_t last = last_message(starts); mark && mark <= common && last >= common &&
      !(restored && common == mark)) {
    if (last > common) split = last;
    else if (!restored) {
      ZERO_CHECK(capture(false));
      result.snapshot_taken = true;
    }
  }
  // The conversation start is kept for later conversations that share the system prompt. It reuses the message split
  // when that lands on it; a read that already resumed past it needs none.
  const size_t start_at=cache_.start_prompt && automatic && !vision ? rounded(messages.conversation_start) : 0;
  const size_t anchor=start_at>=first_place && start_at+1<prompt.size() && start_at>common ? start_at : 0;
  const size_t anchor_split=anchor!=split ? anchor : 0;
  // The old KV prefix identifies a fork, but only replay from the validated
  // restore point can supply the recurrent state at that exact position.
  const size_t prior=split<=matched?std::max(split,common):common;
  const size_t fork=cache_.observed_forks && automatic && diverged && matched>prior &&
      matched-prior>=first_place && !model_.draft_width()?matched:0;
  bool tail_attempted=false;
  size_t kept = common;  // the last checkpoint this read passed
  // Thinking ends by force: its budget is spent, or a second request asked for the answer.
  const auto asked=[&] { return params.answer_now && params.answer_now->load(); };
  const auto spent=[&] { return params.reasoning_budget>=0 && result.completion_tokens>=params.reasoning_budget; };
  bool reasoning=params.reasoning_end.has_value() && (params.reasoning_budget>=0 || params.answer_now);
  const auto select=[&](std::span<const uint32_t> input)->Result<int32_t> {
    if (!reasoning || !(asked() || spent())) return model_.select(input);
    ZERO_CHECK(model_.force_token(uint32_t(*params.reasoning_end)));
    auto closed=model_.select(input);
    ZERO_CHECK(model_.force_token({}));
    if (closed && *closed!=*params.reasoning_end) return failure("reasoning marker selection failed",ErrorCode::internal);
    return closed;
  };
  int32_t token = -1;
  for (size_t at = common; at < prompt.size();) {
    if (wanted && !wanted()) {
      result.interrupted = true;
      return result;
    }
    size_t take = prompt.size() - at;
    // Text checkpoints end before the final token. Vision can select directly from the last batch.
    if (!vision && at + 1 < prompt.size()) take = std::min(take, prompt.size() - 1 - at);
    if (split > at) take = std::min(take, split - at);
    if (fork > at) take=std::min(take,fork-at);
    if (anchor_split > at) take=std::min(take,anchor_split-at);
    take=std::max<size_t>(1,model_.prefill_piece(take));
    const size_t offer=flight?flight->plan(at+take):0;
    if (offer) take=offer-at;
    const auto part = prompt.subspan(at, take);
    at += take;
    if (at == prompt.size()) {
      if (flight) flight->finish();
      // Saving a short suffix can evict the fork we just captured under a tight RAM limit.
      const bool turn=cache_.turn_ends && automatic && !fork && prompt.size()>=first_place &&
                      kept<at-1 && !model_.draft_width();
      if (!vision && (turn || prompt.size()-snapshot_from>=snapshot_prompt)) {
        ZERO_CHECK(capture(true));
        result.snapshot_taken = true;
      }
      ZERO_ASSIGN(selected, select(part));
      token = selected;
      first_token_ = std::chrono::steady_clock::now();
      consumed_.insert(consumed_.end(), part.begin(), part.end());
    } else {
      // Only the last message can be the prompt's tail.
      auto remaining=part;
      while (!remaining.empty()) {
        ZERO_ASSIGN(count,model_.feed_piece(remaining,at<=mark?SIZE_MAX:prompt.size()-at));
        if (!count || count>remaining.size()) return failure("invalid prefill progress",ErrorCode::internal);
        const auto done=remaining.first(count);
        consumed_.insert(consumed_.end(),done.begin(),done.end());
        remaining=remaining.subspan(count);
        if (auto* trace=CacheTrace::current) ++trace->prefill_feeds;
        if (!remaining.empty() && ((progress && !progress(result,uint32_t(at-remaining.size()))) ||
                                   (wanted && !wanted()))) {
          result.interrupted=true;
          return result;
        }
      }
      const bool required=offer || at==split || (anchor && at==anchor) || at-kept>=place_period;
      const bool try_tail=cache_.near_tail && !tail_attempted && !required && automatic &&
                          at>=first_place && at+1<prompt.size() && !model_.draft_width();
      CaptureReasons reasons;
      if (at==fork || try_tail) {
        const auto observed=fork?std::span(&fork,1):std::span<const size_t>{};
        ZERO_ASSIGN(plan,plan_checkpoint({at,prompt.size(),at-take,false},observed,{},false));
        reasons=plan.capture;
      }
      if (!vision && (required || reasons.fork || reasons.near_tail)) {
        ZERO_CHECK(capture(false,reasons.fork || offer,reasons.near_tail,anchor && at==anchor));
        if (offer) {
          // The scheduler has released its turn. A skipped or evicted
          // publication is a normal lookup miss for the waiting requests.
          if (auto* trace=CacheTrace::current) trace->prefill_offer=offer;
          snapshot_from=at;
          flight->finish();
          flight=nullptr;
        }
        if (reasons.fork) {
          snapshot_from=at;
          if (auto* trace=CacheTrace::current) trace->fork_at=at;
        }
        // An optional snapshot cannot reset the spacing of mandatory captures.
        if (reasons.near_tail) tail_attempted=true;
        else kept=at;
        result.snapshot_taken = true;
      }
    }
    if (progress && !progress(result, uint32_t(at))) {
      result.interrupted = true;
      return result;
    }
  }
  std::vector<uint32_t> drafted;
  size_t next = 0;
  // Speculative state can lead the output; count emitted tokens against the free context instead.
  const uint32_t available = context_ - uint32_t(prompt.size());
  const uint32_t output_limit = params.max_tokens ? std::min(params.max_tokens, available) : available;
  while (!is_stop_(token)) {
    // A peer can disconnect while a joint GPU pass drains. Its completed
    // rows remain private and the other peers can still consume their picks.
    if (wanted && !wanted()) {
      result.interrupted=true;
      return result;
    }
    if (reasoning && token==*params.reasoning_end) reasoning=false;
    output_row_=next?uint32_t(next-1):0;
    ZERO_ASSIGN(more, emit(token));
    // A close marker can also be spelled across several ordinary tokens.
    if (reasoning && in_reasoning && !in_reasoning()) reasoning=false;
    ++result.completion_tokens;
    if (!more) return result;
    if (result.completion_tokens >= output_limit) {
      result.finish = Finish::length;
      return result;
    }
    if (next == drafted.size()) {
      if (vision && !result.decode_passes) {
        // Rendering a previous reply can change its tokenization. KV is
        // append-only, so only recurrent state needs a backup at this point.
        ZERO_ASSIGN(saved,model_.keep_vision());
        visual_end_=saved?prompt.size():0;
      }
      ++result.decode_passes;
      next = 0;
      // Verification commits all accepted rows. Leave the first selection
      // past the budget for a separate, GPU-constrained closing marker.
      const auto configured=model_.draft_width();
      auto width=configured;
      if (reasoning && asked()) width=0;
      else if (reasoning && params.reasoning_budget>=0) width=std::min(configured,uint32_t(std::max<int64_t>(0,
          params.reasoning_budget-result.completion_tokens-1)));
      consumed_.push_back(uint32_t(token));
      if (width && context_ - consumed_.size() > width) {
        ZERO_ASSIGN(selected, width==configured ? model_.draft(uint32_t(token)) : model_.draft(uint32_t(token),width));
        if (selected.empty() || selected.size()>size_t(width)+1) return failure("invalid draft result size", ErrorCode::internal);
        consumed_.insert(consumed_.end(), selected.begin(), selected.end() - 1);
        drafted = std::move(selected);
      } else {
        const auto input = uint32_t(token);
        ZERO_ASSIGN(selected, select({&input, 1}));
        drafted.assign(1, uint32_t(selected));
      }
    }
    token = int32_t(drafted[next++]);
  }
  return result;
}

Status Session::save() {
  if (visual_ || cache_.file.empty() || consumed_.empty() || dirty_) return {};
  return model_.save_state(cache_.file);
}

Result<size_t> Session::save_slot(const std::string& path) {
  if (visual_ || dirty_ || consumed_.empty()) return failure("slot has no usable sequence",ErrorCode::validation);
  ZERO_CHECK(model_.save_state(path));
  return consumed_.size();
}

Result<size_t> Session::erase_slot() {
  session_id_.clear();
  const size_t count=consumed_.size();
  dirty_=true;
  ZERO_CHECK(model_.rewind(0));
  consumed_.clear();
  visual_.reset();
  visual_end_=0;
  pending_.reset();
  restore_tried_=true;
  cold_start_=true;
  dirty_=false;
  return count;
}

size_t Session::restore_match(std::span<const uint32_t> prompt) const {
  return pending_?pending_->match(prompt):0;
}

Result<Generation> Session::run(std::span<const uint32_t> prompt, const SamplingParams& params, const TokenSink& emit,
                                const std::function<bool()>& wanted, const PromptProgress& progress,
                                     const std::function<bool()>& in_reasoning,std::shared_ptr<const VisionPrompt> vision) {
  struct Release {
    PrefillFlight* flight;
    ~Release() { if (flight) flight->finish(); }
  } release{flight_};
  if (prompt.empty() || prompt.size() >= context_) return failure("the prompt does not fit the context");
  const auto start = std::chrono::steady_clock::now();
  first_token_ = {};
  const auto drafts = model_.speculation();
  // A slot owns both KV and recurrent state. Only extend it when all
  // previous rows, including visual positions and image contents, match.
  const size_t match=vision?prefix_match(prompt,&vision->identity):0;
  if (match && match<consumed_.size()) {
    dirty_=true;
    ZERO_CHECK(model_.restore_vision(match));
    consumed_.resize(match);
    dirty_=false;
  } else if (vision && !match) {
    ZERO_CHECK(erase_slot());
    ZERO_CHECK(model_.set_vision(*vision));
    visual_=vision->identity;
  } else if (!vision && visual_) {
    auto pending=std::move(pending_);
    ZERO_CHECK(erase_slot());
    pending_=std::move(pending);
  }
  // set_vision synchronously finishes all device copies. A live continuation
  // skips the upload. Only the exact compressed key remains in the slot.
  const bool visual=bool(vision);
  vision.reset();
  auto* trace=SessionTrace::active;
  if(trace) {
    trace->previous=consumed_.size();
    trace->visual=visual;
    trace->input.assign(prompt.begin(),prompt.end());
  }
  TokenSink observed;
  if(trace && trace->observe) observed=[&](int32_t id)->Result<bool> {
    ZERO_ASSIGN(keep,trace->observe(id));
    ZERO_ASSIGN(sent,emit(id));
    return keep && sent;
  };
  // Joint work may run on another worker. Attach the observation to the
  // leased model only for the synchronous generation, including errors.
  const bool watch=trace && trace->growth && !visual;
  if (watch) model_.observe_growth(&*trace->growth);
  auto result = generate(prompt, params, observed?observed:emit, wanted, progress, in_reasoning,visual);
  if (watch) model_.observe_growth(nullptr);
  if (visual && (!result || result->interrupted || (wanted && !wanted()))) ZERO_CHECK(erase_slot());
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
    if(trace) trace->result=*result;
  }
  // After a failure the model's state is unknown: start over next time.
  if (!result) dirty_ = true;
  else if (cache_.all && !result->interrupted) {
    if (const Status saved = save(); !saved) std::cerr << "prompt cache: not saved: " << saved.error().message << std::endl;
  }
  return result;
}
}

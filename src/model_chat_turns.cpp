#include "model_chat.hpp"
#include "model_runner.hpp"

#include <algorithm>
#include <chrono>

namespace zero {
namespace {
using Clock = std::chrono::steady_clock;
double seconds_since(Clock::time_point start) {
  return std::chrono::duration<double>(Clock::now() - start).count();
}
}

ChatTurns::ChatTurns(ModelRunner& runner, uint32_t context, ChatControls controls)
    : runner_(runner), context_(context), controls_(std::move(controls)) {}

Result<std::vector<int32_t>> ChatTurns::step(uint32_t token, uint32_t limit) {
  if (controls_.advance) return controls_.advance(token, limit);
  ZERO_ASSIGN(logits, runner_.forward(token));
  ZERO_ASSIGN(next, controls_.sample(logits));
  return std::vector<int32_t>{next};
}

Status ChatTurns::keep(uint32_t position) {
  if (runner_.position() > position) return runner_.rewind(position);
  return {};
}

Status ChatTurns::generate(std::span<const float> logits, uint32_t previous, uint32_t max_tokens,
    const std::function<Status(int32_t)>& emit, ChatTurnStats& stats) {
  auto start = Clock::now();
  ZERO_ASSIGN(token, controls_.sample(logits));
  stats.prefill_seconds += seconds_since(start);
  // Where `token` belongs; the runner may hold rejected rows beyond it.
  uint32_t position = runner_.position();
  std::vector<int32_t> selected;
  size_t next = 0;
  while (!controls_.is_stop(token)) {
    ZERO_CHECK(emit(token));
    ++stats.generated;
    const bool budget = stats.generated == max_tokens;
    if (budget || position >= context_) {
      // This token never reached the caches. Close the answer the way the
      // template renders it and feed all of it with the next message.
      stats.finish = budget ? ChatFinish::limit : ChatFinish::context;
      pending_.push_back(uint32_t(token));
      if (uint32_t(token) != controls_.end_message) pending_.push_back(controls_.end_message);
      pending_.push_back(controls_.end_sampling);
      return keep(position);
    }
    // The caches consume this token: the last round fed it, or the next step will.
    if (controls_.observe) controls_.observe(uint32_t(token));
    start = Clock::now();
    if (next == selected.size()) {
      ZERO_CHECK(keep(position));
      const auto limit = std::min<uint64_t>(max_tokens - stats.generated, context_ - position);
      ZERO_ASSIGN(following, step(uint32_t(token), uint32_t(limit)));
      if (following.empty()) return failure("a chat step selected no token", ErrorCode::internal);
      selected = std::move(following);
      next = 0;
    }
    stats.decode_seconds += seconds_since(start);
    ++stats.decode_tokens;
    ++position;
    previous = uint32_t(token);
    token = selected[next++];
  }
  stats.finish = ChatFinish::stop;
  if (previous != controls_.end_message) pending_.push_back(controls_.end_message);
  pending_.push_back(uint32_t(token));
  return keep(position);
}

Result<ChatTurnStats> ChatTurns::run(std::span<const uint32_t> message, uint32_t max_tokens,
                                    const std::function<Status(int32_t)>& emit) {
  if (message.empty() || !max_tokens) return failure("a chat turn needs a message and a token budget");
  auto input = pending_;
  input.insert(input.end(), message.begin(), message.end());
  const auto remaining = context_ - std::min(context_, runner_.position());
  if (input.size() > remaining)
    return failure("message needs " + std::to_string(input.size()) + " tokens but " +
                   std::to_string(remaining) + " remain in the context; use /reset");
  ChatTurnStats stats;
  stats.prefill_tokens = input.size();
  const auto start = Clock::now();
  // Input errors leave the runner and this history untouched.
  ZERO_ASSIGN(logits, runner_.prefill(input));
  stats.prefill_seconds = seconds_since(start);
  started_ = true;
  pending_.clear();
  if (controls_.observe)
    for (const uint32_t token : input) controls_.observe(token);
  auto status = generate(logits, input.back(), max_tokens, emit, stats);
  if (!status) {
    if (status.error().code == ErrorCode::invalid_argument) status.error().code = ErrorCode::internal;
    return std::unexpected(std::move(status.error()));
  }
  return stats;
}

Status ChatTurns::reset() {
  ZERO_CHECK(runner_.reset());
  if (controls_.forget) controls_.forget();
  pending_.clear();
  started_ = false;
  return {};
}
}

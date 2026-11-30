#include "model_chat.hpp"
#include "model_runner.hpp"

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

Status ChatTurns::generate(std::span<const float> logits, uint32_t previous, uint32_t max_tokens,
    const std::function<Status(int32_t)>& emit, ChatTurnStats& stats) {
  auto start = Clock::now();
  ZERO_ASSIGN(token, controls_.sample(logits));
  stats.prefill_seconds += seconds_since(start);
  while (!controls_.is_stop(token)) {
    ZERO_CHECK(emit(token));
    ++stats.generated;
    const bool budget = stats.generated == max_tokens;
    if (budget || runner_.position() >= context_) {
      // This token never reached the caches. Close the answer the way the
      // template renders it and feed all of it with the next message.
      stats.finish = budget ? ChatFinish::limit : ChatFinish::context;
      pending_.push_back(uint32_t(token));
      if (uint32_t(token) != controls_.end_message) pending_.push_back(controls_.end_message);
      pending_.push_back(controls_.end_sampling);
      return {};
    }
    start = Clock::now();
    ZERO_ASSIGN(next_logits, runner_.forward(uint32_t(token)));
    ZERO_ASSIGN(next, controls_.sample(next_logits));
    stats.decode_seconds += seconds_since(start);
    ++stats.decode_tokens;
    previous = uint32_t(token);
    token = next;
  }
  stats.finish = ChatFinish::stop;
  if (previous != controls_.end_message) pending_.push_back(controls_.end_message);
  pending_.push_back(uint32_t(token));
  return {};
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
  auto status = generate(logits, input.back(), max_tokens, emit, stats);
  if (!status) {
    if (status.error().code == ErrorCode::invalid_argument) status.error().code = ErrorCode::internal;
    return std::unexpected(std::move(status.error()));
  }
  return stats;
}

Status ChatTurns::reset() {
  ZERO_CHECK(runner_.reset());
  pending_.clear();
  started_ = false;
  return {};
}
}

#include "model_speculative.hpp"

#include "model_runner.hpp"
#include "specialization_ids.hpp"

#include <algorithm>
#include <array>
#include <chrono>

namespace zero {
namespace {
using Clock = std::chrono::steady_clock;
using Milliseconds = std::chrono::duration<double, std::milli>;

// Keeps the verified prefix: the pending token and the accepted proposals.
Status verify_round(ModelRunner& runner, uint32_t pending, std::span<const uint32_t> proposals, size_t vocab,
                    SpeculativeRound& result) {
  const auto start_position = runner.position();
  ZERO_ASSIGN(selected, verify_selected(runner, pending, proposals, vocab));
  result.tokens = std::move(selected);
  result.accepted = result.tokens.size() - 1;
  if (proposals.empty()) return {};
  return runner.rewind(start_position + 1 + uint32_t(result.accepted));
}
}

Result<SpeculativeRound> speculate_mtp(ModelRunner& runner,uint32_t pending,uint32_t maximum,size_t vocab) {
  const auto past=runner.position();
  ZERO_ASSIGN(result,runner.mtp_round(pending,maximum,vocab));
  const auto kept=past+uint32_t(result.tokens.size());
  if (runner.position()>kept) ZERO_CHECK(runner.rewind(kept));
  return result;
}

Result<SpeculativeRound> speculate(ModelRunner& runner, uint32_t pending, uint32_t draft_tokens, size_t vocab) {
  if (draft_tokens >= INKLING_PREFILL_BATCH) return failure("Too many speculative candidates");
  if (!vocab || vocab > runner.vocabulary_size() || vocab > runner.logits_stride()) return failure("Vocabulary exceeds the LM head");
  SpeculativeRound result;
  const auto start_position = runner.position();
  std::array<uint32_t, INKLING_PREFILL_BATCH> inputs{};
  inputs[0] = pending;
  const auto draft_start = Clock::now();
  for (uint32_t i = 0; i < draft_tokens; ++i) {
    ZERO_CHECK(runner.draft_forward(inputs[i]));
    const auto selected = runner.greedy_tokens(vocab);
    if (selected.empty() || selected.back() < 0) return failure("the GPU selected no token", ErrorCode::validation);
    inputs[i+1] = uint32_t(selected.back());
  }
  result.draft_ms = Milliseconds(Clock::now() - draft_start).count();
  result.proposed = draft_tokens;

  const auto verify_start = Clock::now();
  ZERO_CHECK(verify_round(runner, pending, std::span(inputs).subspan(1, draft_tokens), vocab, result));
  result.verify_ms = Milliseconds(Clock::now() - verify_start).count();

  // Each draft forward consumes the token before its proposal. When the
  // entire draft is accepted, consume the last proposal without the LM head.
  const auto reconcile_start = Clock::now();
  if (result.accepted == draft_tokens) {
    ZERO_CHECK(runner.draft_forward(inputs[draft_tokens],false));
  } else {
    ZERO_CHECK(runner.rewind_draft(start_position+1+uint32_t(result.accepted)));
  }
  result.draft_ms += Milliseconds(Clock::now() - reconcile_start).count();
  return result;
}

Result<std::vector<int32_t>> verify_selected(ModelRunner& runner, uint32_t pending,
    std::span<const uint32_t> proposals, size_t vocab) {
  if (proposals.size() >= INKLING_PREFILL_BATCH) return failure("Too many speculative candidates");
  if (!vocab || vocab > runner.vocabulary_size() || vocab > runner.logits_stride())
    return failure("Vocabulary exceeds the logical model vocabulary");
  std::array<uint32_t, INKLING_PREFILL_BATCH> inputs{pending};
  std::ranges::copy(proposals, inputs.begin() + 1);
  const auto count = proposals.size() + 1;
  if (count == 1) {
    ZERO_CHECK(runner.forward(pending));
  } else {
    ZERO_CHECK(runner.verify(std::span(inputs).first(count)));
  }
  const auto rows = runner.greedy_tokens(vocab);
  if (rows.size() != count) return failure("the GPU selected no token", ErrorCode::validation);
  std::vector<int32_t> selected;
  selected.reserve(count);
  for (size_t i = 0; i < count; ++i) {
    if (rows[i] < 0) return failure("Invalid or empty model logits", ErrorCode::validation);
    selected.push_back(rows[i]);
    if (i + 1 == count || uint32_t(rows[i]) != inputs[i + 1]) break;
  }
  return selected;
}

// One submission per token, stopping at the first miss. A rejected guess then
// costs nothing extra, unlike a batch, whose later rows are discarded.
Result<SpeculativeRound> verify_ngram_serial(ModelRunner& runner, uint32_t pending,
    std::span<const uint32_t> proposals, size_t vocab) {
  const auto start = Clock::now();
  SpeculativeRound result;
  result.proposed = proposals.size();
  for (size_t i = 0; i <= proposals.size(); ++i) {
    ZERO_ASSIGN(selected, verify_selected(runner, i ? proposals[i-1] : pending, {}, vocab));
    result.tokens.push_back(selected.front());
    if (i == proposals.size() || uint32_t(selected.front()) != proposals[i]) break;
    ++result.accepted;
  }
  result.verify_ms = Milliseconds(Clock::now() - start).count();
  return result;
}

Result<SpeculativeRound> verify_ngram(ModelRunner& runner, uint32_t pending, std::span<const uint32_t> proposals,
                              size_t vocab) {
  const auto start = Clock::now();
  SpeculativeRound result;
  result.proposed = proposals.size();
  ZERO_CHECK(verify_round(runner, pending, proposals, vocab, result));
  result.verify_ms = Milliseconds(Clock::now() - start).count();
  return result;
}
}

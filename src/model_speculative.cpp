#include "model_speculative.hpp"

#include "model_runner.hpp"
#include "model_sampling.hpp"
#include "specialization_ids.hpp"

#include <algorithm>
#include <array>
#include <chrono>

namespace zero {
namespace {
using Clock = std::chrono::steady_clock;
using Milliseconds = std::chrono::duration<double, std::milli>;

Status verify_greedy(ModelRunner& runner, std::span<const uint32_t> inputs, size_t vocab,
                   SpeculativeRound& result) {
  using model_cli_detail::greedy_token;
  if (inputs.size() == 1) {
    ZERO_ASSIGN(row,runner.forward(inputs.front()));
    ZERO_ASSIGN(token,greedy_token(row.first(vocab),runner));
    result.tokens.push_back(token);
    return {};
  }
  const auto start_position = runner.position();
  ZERO_ASSIGN(rows,runner.verify(inputs));
  for (size_t i = 0; i < inputs.size(); ++i) {
    ZERO_ASSIGN(target,greedy_token(rows.subspan(i*runner.logits_stride(),vocab),runner,i));
    result.tokens.push_back(target);
    if (i + 1 == inputs.size() || uint32_t(target) != inputs[i + 1]) break;
    ++result.accepted;
  }
  return runner.rewind(start_position+1+uint32_t(result.accepted));
}
}

Result<SpeculativeRound> speculate_mtp(ModelRunner& runner,uint32_t pending,uint32_t maximum,size_t vocab) {
  const auto past=runner.position();
  ZERO_ASSIGN(result,runner.mtp_round(pending,maximum,vocab));
  const auto kept=past+uint32_t(result.tokens.size());
  if (runner.position()>kept) ZERO_CHECK(runner.rewind(kept));
  return result;
}

Result<SpeculativeRound> speculate(ModelRunner& runner, uint32_t pending, uint32_t draft_tokens,
                           size_t vocab, std::optional<double> top_p, std::mt19937_64& rng) {
  using namespace model_cli_detail;
  if (draft_tokens >= INKLING_PREFILL_BATCH) return failure("Too many speculative candidates");
  if (!vocab || vocab > runner.vocabulary_size() || vocab > runner.logits_stride()) return failure("Vocabulary exceeds the LM head");
  SpeculativeRound result;
  result.tokens.reserve(draft_tokens + 1);
  const auto start_position = runner.position();
  std::array<uint32_t, INKLING_PREFILL_BATCH> inputs{};
  inputs[0] = pending;
  std::vector<SamplingDistribution> draft_distributions;
  if (top_p) draft_distributions.reserve(draft_tokens);
  const auto draft_start = Clock::now();
  for (uint32_t i = 0; i < draft_tokens; ++i) {
    ZERO_ASSIGN(row,runner.draft_forward(inputs[i]));
    const auto logits=row.first(vocab);
    if (top_p) {
      ZERO_ASSIGN(distribution,nucleus(logits,*top_p));
      draft_distributions.push_back(std::move(distribution));
      ZERO_ASSIGN(token,draft_distributions.back().draw(rng));
      inputs[i+1]=uint32_t(token);
    } else {
      ZERO_ASSIGN(token,greedy_token(logits,runner));
      inputs[i+1]=uint32_t(token);
    }
  }
  result.draft_ms = Milliseconds(Clock::now() - draft_start).count();
  result.proposed = draft_tokens;

  const auto verify_start = Clock::now();
  if (top_p) {
    // Use the baseline M=1 logits for sampled decoding. Batched XMX changes
    // FP32 reduction order, which can change a nucleus near its cutoff.
    for (uint32_t i = 0; i <= draft_tokens; ++i) {
      ZERO_ASSIGN(row,runner.forward(inputs[i]));
      ZERO_ASSIGN(target,nucleus(row.first(vocab),*top_p));
      if (i == draft_tokens) {
        ZERO_ASSIGN(token,target.draw(rng));
        result.tokens.push_back(token);
        break;
      }
      const auto proposal = int32_t(inputs[i + 1]);
      ZERO_ASSIGN(replacement,reject_draft(proposal,target,draft_distributions[i],rng));
      result.tokens.push_back(replacement.value_or(proposal));
      if (replacement) break;
      ++result.accepted;
    }
  } else {
    ZERO_CHECK(verify_greedy(runner,std::span(inputs).first(draft_tokens+1),vocab,result));
  }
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

Result<SpeculativeRound> verify_ngram(ModelRunner& runner, uint32_t pending, std::span<const uint32_t> proposals,
                              size_t vocab, std::optional<double> top_p, std::mt19937_64& rng) {
  if (proposals.size() >= INKLING_PREFILL_BATCH) return failure("Too many speculative candidates");
  if (!vocab || vocab > runner.vocabulary_size() || vocab > runner.logits_stride()) return failure("Vocabulary exceeds the LM head");
  const auto start = Clock::now();
  SpeculativeRound result;
  result.tokens.reserve(proposals.size() + 1);
  result.proposed = proposals.size();
  std::array<uint32_t, INKLING_PREFILL_BATCH> inputs{pending};
  std::ranges::copy(proposals, inputs.begin() + 1);
  if (top_p) {
    // A deterministic proposal has all its draft mass on one token. Drawing
    // from p accepts that token with probability p(proposal) and otherwise
    // draws from the residual. Keep the original M=1 logits and RNG order.
    for (size_t i = 0; i <= proposals.size(); ++i) {
      ZERO_ASSIGN(row,runner.forward(inputs[i]));
      ZERO_ASSIGN(token,model_cli_detail::sample(row.first(vocab),top_p,rng));
      result.tokens.push_back(token);
      if (i == proposals.size() || uint32_t(token) != proposals[i]) break;
      ++result.accepted;
    }
  } else {
    // A non-empty proposal is verified in one target submission. Empty
    // suffixes naturally use verify_greedy's M=1 path.
    ZERO_CHECK(verify_greedy(runner,std::span(inputs).first(proposals.size()+1),vocab,result));
  }
  result.verify_ms = Milliseconds(Clock::now() - start).count();
  return result;
}
}

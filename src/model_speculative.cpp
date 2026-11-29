#include "model_speculative.hpp"

#include "model_runner.hpp"
#include "model_sampling.hpp"
#include "specialization_ids.hpp"

#include <algorithm>
#include <array>
#include <chrono>
#include <stdexcept>

namespace zero {
namespace {
using Clock = std::chrono::steady_clock;
using Milliseconds = std::chrono::duration<double, std::milli>;

void verify_greedy(ModelRunner& runner, std::span<const uint32_t> inputs, size_t vocab,
                   SpeculativeRound& result) {
  using model_cli_detail::greedy_token;
  if (inputs.size() == 1) {
    const auto logits = runner.forward(inputs.front()).first(vocab);
    result.tokens.push_back(greedy_token(logits, runner));
    return;
  }
  const auto start_position = runner.position();
  const auto rows = runner.verify(inputs);
  for (size_t i = 0; i < inputs.size(); ++i) {
    const auto target = greedy_token(rows.subspan(i * runner.logits_stride(), vocab), runner, i);
    result.tokens.push_back(target);
    if (i + 1 == inputs.size() || uint32_t(target) != inputs[i + 1]) break;
    ++result.accepted;
  }
  runner.rewind(start_position + 1 + uint32_t(result.accepted));
}
}

SpeculativeRound speculate(ModelRunner& runner, uint32_t pending, uint32_t draft_tokens,
                           size_t vocab, std::optional<double> top_p, std::mt19937_64& rng) {
  using namespace model_cli_detail;
  if (draft_tokens >= INKLING_PREFILL_BATCH) throw std::invalid_argument("Too many speculative candidates");
  if (vocab > runner.logits_stride()) throw std::invalid_argument("Vocabulary exceeds the LM head");
  SpeculativeRound result;
  result.tokens.reserve(draft_tokens + 1);
  const auto start_position = runner.position();
  std::array<uint32_t, INKLING_PREFILL_BATCH> inputs{};
  inputs[0] = pending;
  std::vector<SamplingDistribution> draft_distributions;
  if (top_p) draft_distributions.reserve(draft_tokens);
  const auto draft_start = Clock::now();
  for (uint32_t i = 0; i < draft_tokens; ++i) {
    const auto logits = runner.draft_forward(inputs[i]).first(vocab);
    if (top_p) {
      draft_distributions.push_back(nucleus(logits, *top_p));
      inputs[i + 1] = draft_distributions.back().draw(rng);
    } else {
      inputs[i + 1] = greedy_token(logits, runner);
    }
  }
  result.draft_ms = Milliseconds(Clock::now() - draft_start).count();
  result.proposed = draft_tokens;

  const auto verify_start = Clock::now();
  if (top_p) {
    // Use the baseline M=1 logits for sampled decoding. Batched XMX changes
    // FP32 reduction order, which can change a nucleus near its cutoff.
    for (uint32_t i = 0; i <= draft_tokens; ++i) {
      const auto target = nucleus(runner.forward(inputs[i]).first(vocab), *top_p);
      if (i == draft_tokens) {
        result.tokens.push_back(target.draw(rng));
        break;
      }
      const auto proposal = int32_t(inputs[i + 1]);
      const auto replacement = reject_draft(proposal, target, draft_distributions[i], rng);
      result.tokens.push_back(replacement.value_or(proposal));
      if (replacement) break;
      ++result.accepted;
    }
  } else {
    verify_greedy(runner, std::span(inputs).first(draft_tokens + 1), vocab, result);
  }
  result.verify_ms = Milliseconds(Clock::now() - verify_start).count();

  // Each draft forward consumes the token before its proposal. When the
  // entire draft is accepted, consume the last proposal without the LM head.
  const auto reconcile_start = Clock::now();
  if (result.accepted == draft_tokens) {
    runner.draft_forward(inputs[draft_tokens], false);
  } else {
    runner.rewind_draft(start_position + 1 + uint32_t(result.accepted));
  }
  result.draft_ms += Milliseconds(Clock::now() - reconcile_start).count();
  return result;
}

SpeculativeRound verify_ngram(ModelRunner& runner, uint32_t pending, std::span<const uint32_t> proposals,
                              size_t vocab, std::optional<double> top_p, std::mt19937_64& rng) {
  if (proposals.size() >= INKLING_PREFILL_BATCH) throw std::invalid_argument("Too many speculative candidates");
  if (vocab > runner.logits_stride()) throw std::invalid_argument("Vocabulary exceeds the LM head");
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
      const auto token = model_cli_detail::sample(runner.forward(inputs[i]).first(vocab), top_p, rng);
      result.tokens.push_back(token);
      if (i == proposals.size() || uint32_t(token) != proposals[i]) break;
      ++result.accepted;
    }
  } else {
    // Probe the first proposal with the M=1 path. Open-ended text commonly
    // has an n-gram hit whose first proposed token is wrong. Avoid recording
    // and submitting a padded verifier graph in that case. If it matches,
    // the remaining proposal rows are verified as one compact batch.
    const auto first = runner.forward(pending).first(vocab);
    const auto target = model_cli_detail::greedy_token(first, runner);
    result.tokens.push_back(target);
    if (proposals.empty() || uint32_t(target) != proposals.front())
      return result;
    ++result.accepted;
    if (proposals.size() == 1) {
      const auto bonus = runner.forward(proposals.front()).first(vocab);
      result.tokens.push_back(model_cli_detail::greedy_token(bonus, runner));
    } else {
      SpeculativeRound tail;
      verify_greedy(runner, proposals, vocab, tail);
      result.accepted += tail.accepted;
      result.tokens.insert(result.tokens.end(), tail.tokens.begin(), tail.tokens.end());
    }
  }
  result.verify_ms = Milliseconds(Clock::now() - start).count();
  return result;
}
}

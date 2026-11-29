#include "model_speculative.hpp"

#include "model_runner.hpp"
#include "model_sampling.hpp"
#include "specialization_ids.hpp"

#include <array>
#include <chrono>
#include <stdexcept>

namespace zero {
namespace {
using Clock = std::chrono::steady_clock;
using Milliseconds = std::chrono::duration<double, std::milli>;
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
      inputs[i + 1] = greedy_token(logits);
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
  } else if (draft_tokens == 0) {
    result.tokens.push_back(greedy_token(runner.forward(pending).first(vocab)));
  } else {
    const auto rows = runner.verify(std::span(inputs).first(draft_tokens + 1));
    for (uint32_t i = 0; i <= draft_tokens; ++i) {
      const auto target = greedy_token(rows.subspan(i * runner.logits_stride(), vocab));
      result.tokens.push_back(target);
      if (i == draft_tokens || uint32_t(target) != inputs[i + 1]) break;
      ++result.accepted;
    }
    runner.rewind(start_position + 1 + uint32_t(result.accepted));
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
}

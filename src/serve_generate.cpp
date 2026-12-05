#include "serve_generate.hpp"
#include "model_sampling.hpp"

#include <algorithm>
#include <limits>

namespace zero::serve {
namespace {
constexpr double greedy_temperature = 1e-4;
// Logits this far below the best (after temperature) carry no visible mass.
constexpr float negligible = 30.f;
}

Result<int32_t> ServeModel::greedy(std::span<const float> logits) { return model_cli_detail::greedy_token(logits); }
Result<std::vector<uint32_t>> ServeModel::draft(uint32_t) { return failure("this model does not draft"); }

Result<int32_t> Session::select(std::span<const float> logits, const SamplingParams& params, std::mt19937_64& rng) {
  if (params.temperature < greedy_temperature) return model_.greedy(logits);
  logits = logits.first(std::min(logits.size(), model_.vocab()));
  ZERO_ASSIGN(best, model_cli_detail::greedy_token(logits));
  const float inverse = float(1 / params.temperature), maximum = logits[size_t(best)];
  // Dropping the tail keeps the nucleus sort short on large vocabularies.
  scaled_.resize(logits.size());
  for (size_t i = 0; i < logits.size(); ++i) {
    const float value = (logits[i] - maximum) * inverse;
    scaled_[i] = value > -negligible ? value : -std::numeric_limits<float>::infinity();
  }
  return model_cli_detail::sample(scaled_, params.top_p, rng);
}

Result<Generation> Session::generate(std::span<const uint32_t> prompt, const SamplingParams& params,
                                     const TokenSink& emit, const std::function<bool()>& wanted) {
  if (dirty_) {
    ZERO_CHECK(model_.rewind(0));
    consumed_.clear();
    dirty_ = false;
  }
  // At least one token is fed again to produce logits.
  const auto mismatch = std::ranges::mismatch(consumed_, prompt);
  size_t common = std::min(size_t(mismatch.in1 - consumed_.begin()), prompt.size() - 1);
  if (common < consumed_.size()) {
    if (!common || !model_.rewind(uint32_t(common))) {
      common = 0;
      ZERO_CHECK(model_.rewind(0));
    }
    consumed_.resize(common);
  }
  Generation result;
  result.prompt_tokens = uint32_t(prompt.size());
  result.cached_tokens = uint32_t(common);
  std::mt19937_64 rng(params.seed);
  const auto rest = prompt.subspan(common);
  std::span<const float> logits;
  const size_t chunk = std::max<size_t>(1, model_.prefill_chunk());
  for (auto left = rest; !left.empty();) {
    if (wanted && !wanted()) {
      result.interrupted = true;
      return result;
    }
    const auto part = left.first(std::min(left.size(), chunk));
    ZERO_ASSIGN(fed, model_.prefill(part));
    logits = fed;
    consumed_.insert(consumed_.end(), part.begin(), part.end());
    left = left.subspan(part.size());
  }
  ZERO_ASSIGN(token, select(logits, params, rng));
  const bool greedy = params.temperature < greedy_temperature;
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
      if (greedy && width && context_ - consumed_.size() > width) {
        ZERO_ASSIGN(selected, model_.draft(uint32_t(token)));
        if (selected.empty()) return failure("a draft step selected no token", ErrorCode::internal);
        consumed_.insert(consumed_.end(), selected.begin(), selected.end() - 1);
        drafted = std::move(selected);
      } else {
        ZERO_ASSIGN(following, model_.forward(uint32_t(token)));
        ZERO_ASSIGN(selected, select(following, params, rng));
        drafted.assign(1, uint32_t(selected));
      }
    }
    token = int32_t(drafted[next++]);
  }
  return result;
}

Result<Generation> Session::run(std::span<const uint32_t> prompt, const SamplingParams& params, const TokenSink& emit,
                                const std::function<bool()>& wanted) {
  if (prompt.empty() || prompt.size() >= context_) return failure("the prompt does not fit the context");
  auto result = generate(prompt, params, emit, wanted);
  // After a failure the model's state is unknown: start over next time.
  if (!result) dirty_ = true;
  return result;
}
}

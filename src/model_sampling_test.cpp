#include "test_support.hpp"
#include "model_sampling.hpp"

#include <array>
#include <cmath>
#include <iostream>
#include <limits>

namespace zero {
namespace {
using namespace model_cli_detail;

constexpr float masked = -std::numeric_limits<float>::infinity();

void check(bool condition, const char* message) {
  if (!condition) test_require(false, message);
}

void test_baseline_sampling() {
  const std::array logits{0.0f, 1.0f, 1.0f, 2.0f, masked};
  const std::array full{3, 2, 3, 3, 3, 3, 3, 3, 3, 3, 3, 2, 0, 3, 3, 3};
  const std::array truncated{2, 3, 1, 2, 1, 2, 3, 1, 1, 3, 3, 3, 3, 3, 2, 1};
  for (double top_p : {1.0, 0.85}) {
    std::mt19937_64 legacy_rng(73), distribution_rng(73);
    const auto distribution = test_value(nucleus(logits, top_p));
    const auto& expected = top_p == 1.0 ? full : truncated;
    for (int32_t token : expected) {
      check(test_value(sample(logits, top_p, legacy_rng)) == token, "baseline seeded draw changed");
      check(test_value(distribution.draw(distribution_rng)) == token, "distribution traversal changed");
    }
    check(legacy_rng == distribution_rng, "draws consumed different RNG state");
  }
  std::mt19937_64 rng(73), untouched(73);
  const std::array tied{masked, 2.0f, 2.0f};
  check(test_value(greedy_token(tied)) == 1 && test_value(sample(tied, std::nullopt, rng)) == 1, "greedy ties use the lowest ID");
  check(rng == untouched, "greedy consumed RNG state");
}

void test_nucleus_support() {
  const std::array scores{0.0f, 0.0f, 0.0f, masked, -1000.0f};
  const auto kept = test_value(nucleus(scores, 0.5));
  check(kept.probability(0) == 0.5 && kept.probability(1) == 0.5, "nucleus weights are renormalized");
  check(kept.probability(2) == 0 && kept.probability(3) == 0 && kept.probability(4) == 0 &&
            kept.probability(-1) == 0 && kept.probability(5) == 0,
        "excluded, masked, underflowed, and missing IDs have zero probability");
  const auto exactly_half = test_value(nucleus(std::array{0.0f, 0.0f}, 0.5));
  check(exactly_half.probability(0) == 1 && exactly_half.probability(1) == 0,
        "exact threshold retains the smallest qualifying nucleus");
  const auto rejected = nucleus(std::array{masked, masked}, 1.0);
  check(!rejected && rejected.error().code == ErrorCode::validation,
        "all-masked logits produced a sampling distribution");
}

void test_acceptance_and_rejection() {
  const auto target = test_value(nucleus(std::array{0.0f, 0.0f, 0.0f, 0.0f, masked}, 1.0));
  const auto draft = test_value(nucleus(std::array{0.0f, masked, masked, masked, 0.0f}, 1.0));
  std::mt19937_64 accepts(6502), rejects(6460);
  // Token 0 has p/q = 1/2. The seeds put the first coin within 0.0002 of either side.
  check(!test_value(reject_draft(0, target, draft, accepts)), "proposal below the acceptance threshold was rejected");
  check(test_value(reject_draft(0, target, draft, rejects)) == 3, "rejection did not draw from the positive residual");
  check(!test_value(reject_draft(0, target, target, accepts)), "identical distributions should always accept");
  check(!test_value(reject_draft(0, draft, target, accepts)), "a proposal with p greater than q should always accept");

  const auto only_one = test_value(nucleus(std::array{masked, 0.0f}, 1.0));
  const auto only_zero = test_value(nucleus(std::array{0.0f, masked}, 1.0));
  check(test_value(reject_draft(0, only_one, only_zero, accepts)) == 1, "zero target support must reject and replace");
  const auto almost_zero = test_value(nucleus(std::array{0.0f, -100.0f}, 1.0));
  check(test_value(reject_draft(1, only_zero, almost_zero, accepts)) == 0,
        "tiny positive residual must survive normalization rounding");
  auto untouched = accepts;
  const auto rejected = reject_draft(1, only_one, only_zero, accepts);
  check(!rejected && rejected.error().code == ErrorCode::invalid_argument,
        "proposal outside draft support was accepted as input");
  check(accepts == untouched, "invalid draft proposal consumed RNG state");
}

void test_rejection_distribution() {
  const auto target = test_value(nucleus(std::array{0.0f, 0.0f, 0.0f, 0.0f, masked, masked, masked, masked, masked, masked}, 1.0));
  const auto draft = test_value(nucleus(std::array{0.0f, 0.0f, masked, masked, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f}, 1.0));
  // The positive residual has fractions 1/6, 1/6, 1/3, 1/3. Accepted
  // proposals supply the remaining mass needed for the uniform target.
  std::mt19937_64 rng(7933);
  std::array<size_t, 4> emitted{}, corrected{};
  size_t rejection_count = 0;
  constexpr size_t trials = 16000;
  for (size_t i = 0; i < trials; ++i) {
    const int32_t proposal = test_value(draft.draw(rng));
    const auto replacement = test_value(reject_draft(proposal, target, draft, rng));
    const int32_t token = replacement.value_or(proposal);
    check(token >= 0 && token < 4, "speculation emitted a token outside target support");
    ++emitted[token];
    if (replacement) {
      ++rejection_count;
      ++corrected[token];
    }
  }
  check(std::abs(double(rejection_count) / trials - 0.75) < 0.015, "unexpected seeded rejection rate");
  for (size_t token = 0; token < emitted.size(); ++token) {
    const double residual = token < 2 ? 1.0 / 6 : 1.0 / 3;
    check(std::abs(double(corrected[token]) / rejection_count - residual) < 0.015,
          "replacement frequencies differ from normalized positive p-q");
    check(std::abs(double(emitted[token]) / trials - 0.25) < 0.015,
          "speculative output frequencies differ from the target distribution");
  }
}
void test_temperature() {
  const std::array logits{2.0f, 1.0f, masked, 0.0f};
  std::mt19937_64 rng(11), untouched(11);
  check(test_value(sample_temperature(logits, 0.0, 0.9, rng)) == 0 && rng == untouched,
        "zero temperature is greedy and draws nothing");
  std::mt19937_64 unit(11), direct(11), cold(11);
  std::array<size_t, 4> warm{}, hot{};
  for (int i = 0; i < 4000; ++i) {
    check(test_value(sample_temperature(logits, 1.0, 0.9, unit)) == test_value(sample(logits, 0.9, direct)),
          "unit temperature keeps the nucleus draws");
    check(test_value(sample_temperature(logits, 1e-30, 1.0, cold)) == 0, "a tiny temperature keeps the top token");
    ++warm[test_value(sample_temperature(logits, 0.5, 1.0, rng))];
    ++hot[test_value(sample_temperature(logits, 4.0, 1.0, rng))];
  }
  // exp(-2) : exp(-4) at T=0.5 and exp(-0.25) : exp(-0.5) at T=4.
  check(std::abs(double(warm[0]) / 4000 - 0.867) < 0.02 && std::abs(double(hot[0]) / 4000 - 0.420) < 0.025 &&
        warm[2] == 0 && hot[2] == 0, "temperature reshapes the distribution and keeps masked tokens out");
  for (const auto& [temperature, top_p] : {std::pair{-1.0, 0.9}, std::pair{double(masked), 0.9},
       std::pair{std::numeric_limits<double>::quiet_NaN(), 0.9}, std::pair{0.7, 0.0}, std::pair{0.0, 1.5}}) {
    const auto result = sample_temperature(logits, temperature, top_p, rng);
    check(!result && result.error().code == ErrorCode::invalid_argument, "invalid sampling settings accepted");
  }
  const auto bad = sample_temperature(std::array{0.0f, std::numeric_limits<float>::quiet_NaN()}, 0.7, 0.9, rng);
  check(!bad && bad.error().code == ErrorCode::validation, "invalid logits accepted");
}
} // namespace

bool run_model_sampling_tests() {
  test_temperature();
  test_baseline_sampling();
  test_nucleus_support();
  test_acceptance_and_rejection();
  test_rejection_distribution();
  return true;
}
} // namespace zero

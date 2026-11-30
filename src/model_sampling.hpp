#pragma once
#include "status.hpp"

#include <cstdint>
#include <optional>
#include <random>
#include <span>
#include <vector>

namespace zero {
class ModelRunner;

namespace model_cli_detail {

class SamplingDistribution {
 public:
  [[nodiscard]] Result<int32_t> draw(std::mt19937_64& rng) const;
  // IDs outside the retained support have probability zero.
  double probability(int32_t token) const;

 private:
  SamplingDistribution() = default;

  friend Result<SamplingDistribution> nucleus(std::span<const float>, double);
  friend Result<std::optional<int32_t>> reject_draft(int32_t, const SamplingDistribution&,
                                              const SamplingDistribution&, std::mt19937_64&);

  double mass(int32_t token) const;
  void add_mass(double mass);

  std::vector<double> masses_;
  std::vector<int32_t> order_;
  double total_ = 0;
  long double sum_error_ = 0;
};

[[nodiscard]] Result<int32_t> greedy_token(std::span<const float> logits);
[[nodiscard]] Result<int32_t> greedy_token(std::span<const float> logits, const ModelRunner&, size_t row = std::dynamic_extent);
[[nodiscard]] Result<SamplingDistribution> nucleus(std::span<const float> logits, double top_p);
[[nodiscard]] Result<int32_t> sample(std::span<const float> logits, std::optional<double> top_p, std::mt19937_64& rng);
// Temperature divides logit differences before the nucleus. Zero is greedy.
[[nodiscard]] Result<int32_t> sample_temperature(std::span<const float> logits, double temperature,
                                                double top_p, std::mt19937_64& rng);

// A proposal must be in the draft support. Acceptance returns nullopt.
[[nodiscard]] Result<std::optional<int32_t>> reject_draft(int32_t proposal, const SamplingDistribution& target,
                                    const SamplingDistribution& draft, std::mt19937_64& rng);

} // namespace model_cli_detail

bool run_model_sampling_tests();
} // namespace zero

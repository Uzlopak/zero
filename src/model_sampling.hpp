#pragma once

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
  int32_t draw(std::mt19937_64& rng) const;
  // IDs outside the retained support have probability zero.
  double probability(int32_t token) const;

 private:
  SamplingDistribution() = default;

  friend SamplingDistribution nucleus(std::span<const float>, double);
  friend std::optional<int32_t> reject_draft(int32_t, const SamplingDistribution&,
                                              const SamplingDistribution&, std::mt19937_64&);

  double mass(int32_t token) const;
  void add_mass(double mass);

  std::vector<double> masses_;
  std::vector<int32_t> order_;
  double total_ = 0;
  long double sum_error_ = 0;
};

int32_t greedy_token(std::span<const float> logits);
int32_t greedy_token(std::span<const float> logits, const ModelRunner&, size_t row = std::dynamic_extent);
SamplingDistribution nucleus(std::span<const float> logits, double top_p);
int32_t sample(std::span<const float> logits, std::optional<double> top_p, std::mt19937_64& rng);

// A proposal must be in the draft support. Acceptance returns nullopt.
std::optional<int32_t> reject_draft(int32_t proposal, const SamplingDistribution& target,
                                    const SamplingDistribution& draft, std::mt19937_64& rng);

} // namespace model_cli_detail

bool run_model_sampling_tests();
} // namespace zero

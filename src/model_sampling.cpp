#include "model_sampling.hpp"
#include "model_runner.hpp"

#include <algorithm>
#include <cmath>
#include <limits>
#include <stdexcept>

namespace zero::model_cli_detail {
namespace {

double uniform(std::mt19937_64& rng) {
  return double(rng() >> 11) * 0x1.0p-53;
}

template <typename Mass, typename Weight>
int32_t draw_weighted(std::span<const int32_t> order, Mass total, Weight weight, std::mt19937_64& rng) {
  if (!(total > 0) || order.empty()) throw std::logic_error("no positive sampling mass");
  Mass draw = uniform(rng) * total;
  int32_t last = -1;
  for (int32_t token : order) {
    const Mass mass = weight(token);
    if (mass == 0) continue;
    if (draw < mass) return token;
    draw -= mass;
    last = token;
  }
  return last;
}

} // namespace

int32_t greedy_token(std::span<const float> logits) {
  constexpr float infinity = std::numeric_limits<float>::infinity();
  if (logits.size() > size_t(std::numeric_limits<int32_t>::max()) + 1)
    throw std::invalid_argument("model vocabulary exceeds the token ID range");

  float maximum = -infinity;
  int32_t best = -1;
  for (size_t i = 0; i < logits.size(); ++i) {
    const float logit = logits[i];
    if (std::isnan(logit) || logit == infinity) throw std::runtime_error("invalid model logit");
    if (logit > maximum) {
      maximum = logit;
      best = static_cast<int32_t>(i);
    }
  }
  if (best < 0) throw std::runtime_error("no sampleable model logits");
  return best;
}

int32_t greedy_token(std::span<const float> logits, const ModelRunner& runner, size_t row) {
  const auto tokens = runner.greedy_tokens(logits.size());
  if (tokens.empty()) return greedy_token(logits);
  if (row == std::dynamic_extent) row = tokens.size() - 1;
  if (row >= tokens.size()) throw std::logic_error("Greedy readback row is outside the active batch");
  const auto token = tokens[row];
  if (token < 0) throw std::runtime_error("Invalid or empty model logits");
  return token;
}

void SamplingDistribution::add_mass(double mass) {
  // Keep the legacy rounded sum for draws and track lost low bits for p-q.
  const double previous = total_;
  total_ += mass;
  sum_error_ += previous >= mass ? (previous - total_) + mass : (mass - total_) + previous;
}

SamplingDistribution nucleus(std::span<const float> logits, double top_p) {
  if (!(top_p > 0 && top_p <= 1)) throw std::invalid_argument("top-p must be in (0, 1]");
  const float maximum = logits[greedy_token(logits)];
  SamplingDistribution result;
  result.masses_.resize(logits.size());
  result.order_.reserve(logits.size());
  for (size_t i = 0; i < logits.size(); ++i) {
    const double mass = std::exp(double(logits[i]) - maximum);
    if (mass == 0) continue;
    result.masses_[i] = mass;
    result.order_.push_back(static_cast<int32_t>(i));
    result.add_mass(mass);
  }
  if (top_p < 1) {
    std::ranges::sort(result.order_, [&](int32_t a, int32_t b) {
      const auto ma = result.masses_[a], mb = result.masses_[b];
      return ma != mb ? ma > mb : a < b;
    });
    const double cutoff = top_p * result.total_;
    result.total_ = 0;
    result.sum_error_ = 0;
    size_t kept = 0;
    do result.add_mass(result.masses_[result.order_[kept++]]);
    while (kept < result.order_.size() && result.total_ < cutoff);
    for (int32_t token : std::span(result.order_).subspan(kept)) result.masses_[token] = 0;
    result.order_.resize(kept);
  }
  return result;
}

double SamplingDistribution::mass(int32_t token) const {
  return token >= 0 && static_cast<size_t>(token) < masses_.size() ? masses_[token] : 0;
}

double SamplingDistribution::probability(int32_t token) const {
  const double weight = mass(token);
  return weight == 0 ? 0 : static_cast<double>(weight / (total_ + sum_error_));
}

int32_t SamplingDistribution::draw(std::mt19937_64& rng) const {
  return draw_weighted(order_, total_, [&](int32_t token) { return masses_[token]; }, rng);
}

int32_t sample(std::span<const float> logits, std::optional<double> top_p, std::mt19937_64& rng) {
  return top_p ? nucleus(logits, *top_p).draw(rng) : greedy_token(logits);
}

std::optional<int32_t> reject_draft(int32_t proposal, const SamplingDistribution& target,
                                    const SamplingDistribution& draft, std::mt19937_64& rng) {
  const long double q = draft.mass(proposal);
  if (q == 0) throw std::invalid_argument("proposal is outside the draft support");
  const long double p = target.mass(proposal);
  const auto ratio = (p * (draft.total_ + draft.sum_error_)) / (q * (target.total_ + target.sum_error_));
  if (uniform(rng) < ratio) return std::nullopt;

  // Cross-multiplying gives masses proportional to p-q. Subtract the main
  // sums before adding their corrections so a tiny residual stays visible.
  const auto residual = [&](int32_t token) {
    const long double a = target.masses_[token], b = draft.mass(token);
    const long double difference = (a * draft.total_ - b * target.total_) +
                                   (a * draft.sum_error_ - b * target.sum_error_);
    return std::max(0.0L, difference);
  };
  long double total = 0;
  for (int32_t token : target.order_) total += residual(token);
  return draw_weighted(target.order_, total, residual, rng);
}

} // namespace zero::model_cli_detail

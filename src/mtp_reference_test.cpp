#include "mtp_reference.hpp"
#include "test_support.hpp"

#include <algorithm>
#include <cmath>
#include <random>

namespace zero {
namespace {
constexpr uint32_t kPositions = 16, kAnchor = 10;

MtpWeights tiny_weights(std::vector<uint32_t> local) {
  MtpConfig c;
  c.hidden = 8; c.layers = 2; c.q_heads = 4; c.kv_heads = 2; c.head_dim = 4; c.intermediate = 12;
  c.vocab = 16; c.rank = 3; c.block = 4; c.window = 3; c.rope_theta = 100; c.local_layers = std::move(local);
  std::mt19937 rng(7);
  std::normal_distribution<float> normal(0.0f, 0.4f);
  const auto make = [&](size_t n, float offset = 0.0f) {
    std::vector<float> values(n);
    for (float& v : values) v = offset + normal(rng);
    return values;
  };
  const size_t h = c.hidden, q = 16, kv = 8, i = c.intermediate, r = c.rank;
  MtpWeights w{c, make((c.layers + 1) * kMtpTaps), make(h), make(h, 1), {}, make(h, 1), make(c.vocab * r),
               make(3 * r * (2 * r + 2 * h)), make(3 * r), make(h * r), make(h)};
  for (uint32_t l = 0; l < c.layers; ++l)
    w.layers.push_back({make(h, 1), make(h, 1), make(h, 1), make(4, 1), make(4, 1), make(4, 1),
                        make(q * h), make(kv * h), make(kv * h), make(h * q), make(kv * h), make(kv * h),
                        make(i * h), make(i * h), make(h * i)});
  return w;
}

std::vector<float> features(uint32_t rows, uint32_t seed = 11) {
  std::mt19937 rng(seed);
  std::normal_distribution<float> normal;
  std::vector<float> values(size_t(rows) * kMtpTaps * 8);
  for (float& v : values) v = normal(rng);
  return values;
}

std::vector<float> hidden_for(const MtpWeights& weights, const std::vector<float>& context,
                              uint32_t anchor = kAnchor) {
  auto reference = test_value(MtpReference::create(weights, kPositions));
  test_ok(reference.ingest(context, 0));
  return test_value(reference.forward(std::vector<float>(8, 0.25f), anchor));
}

float distance(const std::vector<float>& a, const std::vector<float>& b) {
  test_require(a.size() == b.size(), "shape");
  float worst = 0;
  for (size_t i = 0; i < a.size(); ++i) worst = std::max(worst, std::abs(a[i] - b[i]));
  return worst;
}

void perturb(std::vector<float>& context, uint32_t position, uint32_t tap) {
  const auto index = (size_t(position) * kMtpTaps + tap) * 8 + 1;
  test_require(tap < kMtpTaps && index < context.size(),"context perturbation outside fixture");
  context[index] += 3.0f;
}

void check_context_rules() {
  const auto local = tiny_weights({0, 1});
  const auto context = features(kAnchor);
  const auto base = hidden_for(local, context);
  test_require(base.size() == 4 * 8 && std::ranges::all_of(base, [](float v) { return std::isfinite(v); }),
               "block shape");
  test_require(distance(base, hidden_for(local, context)) == 0, "determinism");
  // Window 3 before the block start: positions 7..9 are visible, 6 is not.
  auto outside = context, inside = context;
  perturb(outside, 6, 0);
  perturb(inside, 7, 0);
  test_require(distance(base, hidden_for(local, outside)) == 0, "local layers saw past their window");
  test_require(distance(base, hidden_for(local, inside)) > 1e-4f, "window context ignored");
  const auto global = tiny_weights({0});
  test_require(distance(hidden_for(global, context), hidden_for(global, outside)) > 1e-6f,
               "global layer ignored old context");
  // Positions at and after the anchor belong to the block, so a rewound
  // sequence matches one that never saw them.
  test_require(distance(hidden_for(global, features(kAnchor), 8),
                        hidden_for(global, {context.begin(), context.begin() + 8 * kMtpTaps * 8}, 8)) == 0,
               "stale rows survived a rewind");
}

void check_fusion_weights() {
  auto weights = tiny_weights({0, 1});
  // Every row selects tap 2 alone.
  for (size_t row = 0; row < 3; ++row)
    for (size_t tap = 0; tap < kMtpTaps; ++tap) weights.fuse[row * kMtpTaps + tap] = tap == 2 ? 60.0f : -60.0f;
  const auto context = features(kAnchor);
  auto ignored = context, used = context;
  perturb(ignored, 9, 0);
  perturb(used, 9, 2);
  const auto base = hidden_for(weights, context);
  test_require(distance(base, hidden_for(weights, ignored)) < 1e-5f, "unselected tap leaked");
  test_require(distance(base, hidden_for(weights, used)) > 1e-4f, "selected tap ignored");
}

void check_rollout() {
  auto weights = tiny_weights({0});
  auto reference = test_value(MtpReference::create(weights, kPositions));
  test_ok(reference.ingest(features(kAnchor), 0));
  const auto hidden = test_value(reference.forward(std::vector<float>(8, 0.5f), kAnchor));
  std::vector<std::vector<float>> seen;
  const auto head = [&](std::span<const float> x) {
    seen.emplace_back(x.begin(), x.end());
    return std::vector<float>(x.begin(), x.end());
  };
  const auto steps = test_value(reference.rollout(hidden, 3, kAnchor, head));
  test_require(steps.size() == 3 && seen.size() == 3, "draft steps");
  for (size_t i = 0; i < steps.size(); ++i) {
    const auto& s = steps[i];
    // The head reads hidden row i + 1 plus the projected latent and bias.
    for (size_t j = 0; j < 8; ++j) {
      float expected = hidden[(i + 1) * 8 + j] + weights.hidden_out_bias[j];
      for (size_t k = 0; k < 3; ++k) expected += weights.hidden_out[j * 3 + k] * s.latent[k];
      test_require(std::abs(seen[i][j] - expected) < 1e-5f, "head input");
    }
    test_require(s.token == uint32_t(std::ranges::max_element(s.logits) - s.logits.begin()), "argmax");
    test_require(std::ranges::all_of(s.state, [](float v) { return std::abs(v) <= 1; }), "bounded state");
  }
  // A different anchor token changes the recurrent state from the first step.
  const auto other = test_value(reference.rollout(hidden, 4, kAnchor, head));
  test_require(distance(steps[0].state, other[0].state) > 1e-5f, "anchor embedding ignored");
  test_require(!reference.rollout(hidden, 99, kAnchor, head), "anchor outside vocabulary");
  test_require(!reference.forward(std::vector<float>(8), 12), "unseen context accepted");
  test_require(!reference.forward(std::vector<float>(7), kAnchor), "short embedding accepted");
  test_require(!reference.ingest(features(4), 14), "context beyond capacity");
}
}

bool run_mtp_reference_tests() {
  auto incomplete = tiny_weights({0});
  incomplete.layers[0].q.clear();
  test_require(!MtpReference::create(std::move(incomplete), kPositions), "accepted missing draft Q weights");
  auto short_head = tiny_weights({0});
  short_head.rnn.pop_back();
  test_require(!MtpReference::create(std::move(short_head), kPositions), "accepted truncated Markov weights");
  check_context_rules();
  check_fusion_weights();
  check_rollout();
  std::cout << "PASS mtp_reference\n";
  return true;
}
}

#include "model_sampler.hpp"
#include "model_sampler_reference.hpp"
#include "specialization_ids.hpp"

#include <algorithm>
#include <array>
#include <iostream>
#include <limits>
#include <numeric>

namespace zero {
namespace {
constexpr float masked = -std::numeric_limits<float>::infinity();

struct Harness {
  VkDeviceContext& ctx;
  uint32_t vocab, stride;
  Buffer logits, partials, params, output, step;
  GpuSampler sampler;
  KernelBatch batch;
  uint32_t registers = 0;

  static Harness create(VkDeviceContext& ctx, std::span<const float> visible) {
    const auto vocab = uint32_t(visible.size()), stride = vocab + 7;
    // Padded values beyond the vocabulary must never be drawn or counted.
    std::vector<float> row(stride, 1000.0f);
    std::ranges::copy(visible, row.begin());
    const uint32_t tiles = (vocab + INKLING_GREEDY_CHUNK - 1) / INKLING_GREEDY_CHUNK;
    Harness h{ctx, vocab, stride, test_value(kernel_upload<float>(ctx, row)),
        test_value(kernel_buffer(ctx, size_t(tiles) * 8)), test_value(kernel_buffer(ctx, sizeof(SampleParams))),
        test_value(kernel_buffer(ctx, 4)), test_value(kernel_upload<uint32_t>(ctx, std::array{0u,1u,0u,0u})),
        test_value(GpuSampler::create(ctx, vocab)), test_value(KernelBatch::create(ctx))};
    test_ok(h.batch.add("argmax partials", "inkling_greedy", {1, stride, vocab, 1, 0}, {tiles, 1, 1},
        {{0, h.logits}, {1, h.partials, true}, {10, h.step}}));
    test_ok(h.batch.add("argmax merge", "inkling_greedy", {1, stride, vocab, 1, 1}, {1, 1, 1},
        {{1, h.partials}, {2, h.sampler.argmax(), true}, {10, h.step}}));
    test_ok(h.sampler.record(h.batch, h.logits, h.params, h.output));
    for (const auto& m : h.batch.measurements()) {
      test_require(m.diagnostics.registers <= 64 && !m.diagnostics.spills && !m.diagnostics.fills,
                   "sampler exceeded 64 GRFs or spilled");
      h.registers = std::max(h.registers, m.diagnostics.registers);
    }
    return h;
  }
  int32_t draw(double temperature, double top_p, double uniform) {
    *params.data<SampleParams>() = test_value(sample_params(temperature, top_p, uniform));
    *output.data<int32_t>() = -77;
    test_ok(batch.run());
    return *output.data<int32_t>();
  }
};

// Draw at the midpoint of chosen reference intervals, where rounding cannot
// move a draw across a boundary. Includes the first and last kept token.
void check_distribution(Harness& h, std::span<const float> logits, double temperature, double top_p) {
  const auto expected = reference_probabilities(logits, temperature, top_p);
  std::vector<std::pair<double, int32_t>> intervals;
  double before = 0;
  for (size_t i = 0; i < expected.size(); ++i) {
    if (expected[i] > 2e-5) intervals.push_back({before + expected[i] / 2, int32_t(i)});
    before += expected[i];
  }
  test_require(!intervals.empty(), "sampler test has no testable interval");
  const size_t picks = std::min<size_t>(intervals.size(), 24);
  for (size_t p = 0; p < picks; ++p) {
    const auto [uniform, token] = intervals[picks == 1 ? 0 : p * (intervals.size() - 1) / (picks - 1)];
    const auto actual = h.draw(temperature, top_p, uniform);
    if (actual != token)
      test_require(false, "sampler vocab=" + std::to_string(h.vocab) + " T=" + std::to_string(temperature) +
          " p=" + std::to_string(top_p) + " u=" + std::to_string(uniform) + " token=" +
          std::to_string(actual) + " expected=" + std::to_string(token));
  }
  // Extreme draws stay inside the nucleus.
  for (const double uniform : {0.0, 0.25, 0.5, 0.75, 1.0 - 1e-12}) {
    const auto actual = h.draw(temperature, top_p, uniform);
    test_require(actual >= 0 && uint32_t(actual) < h.vocab && expected[actual] > 0,
                 "sampler left the nucleus: token=" + std::to_string(actual) + " u=" + std::to_string(uniform));
  }
}

std::vector<float> scores(uint32_t vocab, uint32_t seed) {
  std::mt19937 rng(seed);
  std::vector<float> values(vocab);
  for (auto& v : values) v = float(rng() % 4096) / 1024.0f - 6.0f;
  // A few leaders in different chunks give the nucleus testable intervals.
  for (uint32_t i = 0; i < std::min(vocab, 12u); ++i)
    values[(uint64_t(i) * 7919 + 3) % vocab] = 6.0f - float(i) * 0.31f;
  return values;
}
}

bool run_gpu_sampler_tests() {
  auto ctx = test_value(VkDeviceContext::create());
  for (const auto& [temperature, top_p, uniform] : {std::array{0.0, 0.9, 0.5}, std::array{-1.0, 0.9, 0.5},
       std::array{double(-masked), 0.9, 0.5}, std::array{0.7, 0.0, 0.5}, std::array{0.7, 1.5, 0.5},
       std::array{0.7, 0.9, 1.0}, std::array{0.7, 0.9, -0.1}})
    test_require(!sample_params(temperature, top_p, uniform), "invalid sampling settings accepted");
  uint32_t registers = 0;
  for (uint32_t vocab : {1u, 29u, 4096u, 4097u, 10000u, 200058u}) {
    const auto logits = scores(vocab, vocab);
    auto h = Harness::create(ctx, logits);
    for (double temperature : {0.05, 0.7, 1.0, 2.5})
      for (double top_p : {0.1, 0.5, 0.9, 1.0}) check_distribution(h, logits, temperature, top_p);
    registers = std::max(registers, h.registers);
  }
  // Equal scores keep the lowest IDs, across chunk boundaries as well.
  for (uint32_t vocab : {5u, 10000u}) {
    std::vector<float> flat(vocab, 0.25f);
    flat.back() = -5.0f;
    auto h = Harness::create(ctx, flat);
    for (double top_p : {0.3001, 0.5001, 0.9001, 1.0}) check_distribution(h, flat, 1.0, top_p);
  }
  {
    std::vector<float> sparse(9000, masked);
    for (const auto& [id, value] : {std::pair{4100u, 1.0f}, std::pair{4101u, 1.0f}, std::pair{8999u, 2.0f}})
      sparse[id] = value;
    auto h = Harness::create(ctx, sparse);
    for (double top_p : {0.4, 0.8, 1.0}) check_distribution(h, sparse, 0.9, top_p);
    check_distribution(h, sparse, 1e-30, 0.9);
    // One graph is reused as the logits change between submissions.
    h.logits.data<float>()[17] = 40.0f;
    test_require(h.draw(0.7, 0.9, 0.99) == 17, "sampler kept stale state between submissions");
    for (const float bad : {std::numeric_limits<float>::quiet_NaN(), -masked}) {
      h.logits.data<float>()[5000] = bad;
      test_require(h.draw(0.7, 0.9, 0.5) == -1, "sampler accepted an invalid logit");
    }
    std::fill_n(h.logits.data<float>(), 9000, masked);
    test_require(h.draw(0.7, 0.9, 0.5) == -1, "sampler drew from fully masked logits");
  }
  std::cout << "PASS gpu_sampler matches the CPU nucleus; max GRFs=" << registers
            << ", zero spills/fills\n";
  return true;
}
}

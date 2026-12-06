// The Level Zero temperature/top-p sampler against the Vulkan GpuSampler: the same logits, temperature, top-p and draw
// must select the same token, with identical sampler state. argv[1] is the directory of assembled Level Zero modules.
#include "model_sampler.hpp"
#include "ze_parity.hpp"
#include <cmath>
#include <limits>

namespace {
using namespace zero;
using namespace zero::parity;

constexpr uint32_t kVocab = 9000;  // three 4096-id chunks, the last partial

// One selection: the greedy argmax first (its merge writes the sampler state), then the sampler passes.
void select(const Both& both, const ZeKernel& greedy, const ZeKernel& sample, const std::vector<float>& logits,
            double temperature, double top_p, double uniform) {
  const auto params = test_value(sample_params(temperature, top_p, uniform));
  const uint32_t tiles = (kVocab + 1023) / 1024;
  Pair l(both, logits), partial(both, std::vector<float>(tiles * 2, 0.f)), token(both, std::vector<float>(1, 0.f));
  const Buffer vk_step = test_value(kernel_upload(both.vk, std::span<const float>(std::vector<float>(4, 0.f))));
  const Buffer vk_params = test_value(kernel_upload(both.vk, std::span<const SampleParams>(&params, 1)));
  auto sampler = test_value(GpuSampler::create(both.vk, kVocab));
  auto vulkan = test_value(KernelBatch::create(both.vk, 40));
  test_ok(vulkan.add("partials", "inkling_greedy", {1, kVocab, kVocab, 1, 0}, {tiles, 1, 1}, {{0, l.vk}, {1, partial.vk, true}, {10, vk_step}}));
  test_ok(vulkan.add("merge", "inkling_greedy", {1, kVocab, kVocab, 1, 1}, {1, 1, 1}, {{1, partial.vk}, {2, sampler.argmax(), true}, {10, vk_step}}));
  test_ok(sampler.record(vulkan, l.vk, vk_params, token.vk));
  test_ok(vulkan.prepare()); test_ok(vulkan.run());

  constexpr uint32_t kBins = 64;
  auto make = [&](size_t bytes) { return test_value(ZeBuffer::create(both.ze, bytes)); };
  auto state = make(16 * 4), parts = make(size_t((kVocab + 4095) / 4096) * kBins * 4), ze_params = make(sizeof params);
  std::memcpy(ze_params.mapped(), &params, sizeof params);
  auto level_zero = test_value(ZeBatch::create(both.ze, 40));
  test_ok(level_zero.add("partials", greedy, {tiles, 1, 1}, {128, 1, 1}, {l.ze, partial.ze, state, ZeArg::u32(kVocab), ZeArg::u32(0), ZeArg::u32(tiles)}));
  test_ok(level_zero.add("merge", greedy, {1, 1, 1}, {128, 1, 1}, {l.ze, partial.ze, state, ZeArg::u32(kVocab), ZeArg::u32(1), ZeArg::u32(tiles)}));
  const uint32_t chunks = (kVocab + 4095) / 4096;
  auto pass = [&](uint32_t mode, uint32_t groups) {
    test_ok(level_zero.add("sample", sample, {groups, 1, 1}, {128, 1, 1}, {l.ze, state, parts, ze_params, token.ze, ZeArg::u32(kVocab), ZeArg::u32(mode)}));
  };
  pass(0, 1);
  for (int i = 0; i < 6; ++i) { pass(1, chunks); pass(2, 1); }
  pass(3, chunks); pass(4, 1); pass(5, 1);
  test_ok(level_zero.prepare()); test_ok(level_zero.run());
  const int32_t expected = *token.vk.data<int32_t>(), actual = *token.ze.data<int32_t>();
  test_require(expected == actual, "sampler: Level Zero token " + std::to_string(actual) + " differs from Vulkan " + std::to_string(expected));
  test_require(std::memcmp(sampler.argmax().mapped(), state.mapped(), 9 * 4) == 0, "sampler: state differs from Vulkan");
}
}

int main(int argc, char** argv) {
  test_require(argc == 2, "usage: ze_parity_sample_test <module directory>");
  auto vk = test_value(VkDeviceContext::create(false));
  auto ze = test_value(ZeContext::create());
  const Both both{vk, *ze, argv[1]};
  auto greedy_module = both.module("greedy"), sample_module = both.module("sample");
  auto greedy = test_value(greedy_module.kernel("greedy"));
  auto sample = test_value(sample_module.kernel("sample"));
  test_require(sample.info().spill_bytes == 0, "sample spills");
  std::mt19937 rng(7);
  const double temperatures[] = {0.2, 0.7, 1.0, 1.8}, top_ps[] = {0.1, 0.6, 0.95, 1.0};
  for (uint32_t scenario = 0; scenario < 16; ++scenario) {
    auto logits = noise(kVocab, 300 + scenario, scenario % 3 == 0 ? 12.f : 4.f);
    if (scenario % 4 == 1) for (uint32_t i = 0; i < kVocab; i += 5) logits[i] = -std::numeric_limits<float>::infinity();
    if (scenario % 4 == 2) for (uint32_t i = 100; i < 3000; ++i) logits[i] = 3.5f;  // many ties at one value
    if (scenario % 4 == 3) { logits[17] = 9.f; logits[5000] = 9.f; }                  // a tied peak
    for (double temperature : temperatures) for (double top_p : top_ps)
      select(both, greedy, sample, logits, temperature, top_p, double(rng() >> 11) * 0x1.0p-53);
  }
}

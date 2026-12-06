// The Level Zero draft gate against shaders/qwen35_draft_gate.comp: tile sums, the stop decision, the cleared launch
// arguments and the finished row count must all match. argv[1] is the directory of assembled Level Zero modules.
#include "qwen35_step.hpp"
#include "ze_parity.hpp"
#include <limits>

namespace {
using namespace zero;
using namespace zero::parity;

constexpr uint32_t kVocab = 2500, kTiles = (kVocab + 1023) / 1024, kSlots = 64;

std::vector<uint32_t> bits(const std::vector<float>& values) {
  std::vector<uint32_t> words(values.size());
  std::memcpy(words.data(), values.data(), values.size() * 4);
  return words;
}

void gate(const Both& both, float p_min, uint32_t n_min, uint32_t seed) {
  auto module = both.module("draft_gate");
  auto kernel = test_value(module.kernel("draft_gate"));
  test_require(kernel.info().spill_bytes == 0, "draft_gate spills");
  auto exact = noise(kVocab, 700 + seed, 4.f), screen = noise(kVocab, 710 + seed, 4.f);
  for (uint32_t i = 5; i < kVocab; i += 7) exact[i] = -std::numeric_limits<float>::infinity();  // masked rows use the screen
  const int32_t pick = 3;  // not masked
  Words e(both, bits(exact)), s(both, bits(screen)), best(both, {uint32_t(pick)}), partials(both, std::vector<uint32_t>(kTiles, 0));
  Qwen35DraftGate limits{};
  limits.p_min = p_min; limits.n_min = n_min;
  std::vector<uint32_t> state_words(sizeof limits / 4);
  std::memcpy(state_words.data(), &limits, sizeof limits);
  Words state(both, state_words), step(both, {5, 9, 0, 0}), ids(both, {1, 9, 0, 0});
  auto vk_gate = test_value(KernelGate::create(both.vk));
  auto ze_gate = test_value(ZeGate::create(both.ze));
  std::mt19937 rng(720 + seed);
  for (uint32_t slot = 0; slot < kSlots; ++slot) {
    uint32_t grid[3] = {1 + rng() % 9, 1 + rng() % 3, 1};
    std::memcpy(static_cast<char*>(vk_gate.grids.mapped()) + slot * 12, grid, 12);
    std::memcpy(static_cast<char*>(ze_gate.grids.mapped()) + slot * 16, grid, 12);
  }
  vk_gate.open(); ze_gate.open();
  const auto run = [&](uint32_t draft, uint32_t mode) {
    const uint32_t groups = mode ? 1 : kTiles;
    auto vulkan = test_value(KernelBatch::create(both.vk, 1));
    test_ok(vulkan.add("gate", "qwen35_draft_gate", {draft, kSlots, kVocab, 1, mode}, {groups, 1, 1},
        {{0, s.vk}, {1, e.vk}, {2, best.vk}, {3, partials.vk, true}, {4, state.vk, true}, {5, vk_gate.args, true},
         {6, vk_gate.grids}, {7, step.vk, true}, {8, ids.vk, true}}));
    test_ok(vulkan.prepare()); test_ok(vulkan.run());
    auto level_zero = test_value(ZeBatch::create(both.ze, 1));
    test_ok(level_zero.add("gate", kernel, {groups, 1, 1}, {128, 1, 1},
        {s.ze, e.ze, best.ze, partials.ze, state.ze, ze_gate.args, ze_gate.grids, step.ze, ids.ze,
         ZeArg::u32(draft), ZeArg::u32(kVocab), ZeArg::u32(mode)}));
    test_ok(level_zero.prepare()); test_ok(level_zero.run());
    partials.same("gate partials"); state.same("gate state"); step.same("gate step"); ids.same("gate ids");
    for (uint32_t slot = 0; slot < kSlots; ++slot)
      test_require(std::memcmp(static_cast<char*>(vk_gate.args.mapped()) + slot * 12,
                               static_cast<char*>(ze_gate.args.mapped()) + slot * 16, 12) == 0, "gate arguments differ");
  };
  for (uint32_t draft = 1; draft <= 3; ++draft) { run(draft, 0); run(draft, 1); }
  run(3, 2);
}
}

int main(int argc, char** argv) {
  test_require(argc == 2, "usage: ze_parity_gate_test <module directory>");
  auto vk = test_value(VkDeviceContext::create(false));
  auto ze = test_value(ZeContext::create());
  const Both both{vk, *ze, argv[1]};
  uint32_t seed = 0;
  for (float p_min : {0.f, 0.002f, 0.01f, 0.5f}) for (uint32_t n_min : {0u, 2u}) gate(both, p_min, n_min, seed++);
}

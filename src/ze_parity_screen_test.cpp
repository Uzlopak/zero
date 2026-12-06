// The Level Zero draft-screen kernels against the Vulkan ones they replace: the same inputs must give the same bits.
// argv[1] is the directory of assembled Level Zero modules.
#include "ze_parity.hpp"
#include <cmath>

namespace {
using namespace zero;
using namespace zero::parity;

struct Words {  // the same words in a Vulkan and a Level Zero buffer
  Buffer vk;
  ZeBuffer ze;
  Words(const Both& both, const std::vector<uint32_t>& values)
      : vk(test_value(kernel_upload(both.vk, std::span<const uint32_t>(values)))),
        ze(test_value(ZeBuffer::create(both.ze, values.size() * 4))) {
    std::memcpy(ze.mapped(), values.data(), values.size() * 4);
  }
};

void screen(const Both& both) {
  constexpr uint32_t k = 2048, n = 100, blocks = k / 32, tiles = (n + 15) / 16;
  auto module = both.module("screen");
  auto kernel = test_value(module.kernel("screen"));
  test_require(kernel.info().spill_bytes == 0, "screen spills");
  for (uint32_t seed = 0; seed < 4; ++seed) {
    std::mt19937 rng(400 + seed);
    std::vector<uint32_t> codes(size_t(tiles) * blocks * 16 * 2), steps(size_t(tiles) * blocks * 8), x(blocks + k / 4);
    for (auto& c : codes) c = rng();
    auto half = [&] { return (8u + rng() % 8u) << 10 | (rng() & 0x3FFu); };
    for (auto& s : steps) s = half() | (half() << 16);
    for (uint32_t b = 0; b < blocks; ++b) x[b] = std::bit_cast<uint32_t>(0.001f + float(rng() % 1000) * 1e-5f);
    for (uint32_t i = blocks; i < x.size(); ++i) x[i] = rng();
    Words c(both, codes), s(both, steps), a(both, x);
    Pair y(both, std::vector<float>(n, 0.f));
    auto vulkan = test_value(KernelBatch::create(both.vk, 1));
    test_ok(vulkan.add("screen", "qwen35_screen", {1, k, n, 1, 1}, {(tiles + 7) / 8, 1, 1},
                       {{0, a.vk}, {1, c.vk}, {2, s.vk}, {3, y.vk, true}}));
    test_ok(vulkan.prepare()); test_ok(vulkan.run());
    auto level_zero = test_value(ZeBatch::create(both.ze, 1));
    test_ok(level_zero.add("screen", kernel, {(tiles + 7) / 8, 1, 1}, {128, 1, 1},
                           {a.ze, c.ze, s.ze, y.ze, ZeArg::u32(k), ZeArg::u32(n)}));
    test_ok(level_zero.prepare()); test_ok(level_zero.run());
    same_bits(y, n, "screen");
  }
}
void screen_rescore(const Both& both) {
  constexpr uint32_t k = 2048, n = 100, panels = k / 16;
  constexpr float margin = 5.f;
  auto module = both.module("screen_rescore");
  auto kernel = test_value(module.kernel("screen_rescore"));
  test_require(kernel.info().spill_bytes == 0, "screen_rescore spills");
  for (uint32_t seed = 0; seed < 6; ++seed) {
    std::mt19937 rng(500 + seed);
    std::vector<uint32_t> words(size_t(n) * panels * 4), scales(size_t(n) * panels / 4);
    for (auto& w : words) w = rng();
    auto half = [&] { return uint32_t(rng() & 0x8000u) | ((8u + rng() % 8u) << 10) | (rng() & 0x3FFu); };
    for (auto& s : scales) s = half() | (half() << 16);
    // Screen scores near each other so some rows fall inside the margin and some outside.
    auto scores = noise(n, 510 + seed, 6.f);
    int32_t pick = 0;
    for (uint32_t i = 1; i < n; ++i) if (scores[i] > scores[pick]) pick = int32_t(i);
    if (seed == 5) pick = -1;
    Pair x(both, noise(k, 520 + seed, 3.f)), y(both, std::vector<float>(n, 0.f)), screen(both, scores);
    Words w(both, words), s(both, scales), best(both, {uint32_t(pick)});
    auto vulkan = test_value(KernelBatch::create(both.vk, 1));
    test_ok(vulkan.add("rescore", "qwen35_screen_rescore", {1, k, n, 5, 1}, {(n + 7) / 8, 1, 1},
                       {{0, x.vk}, {1, w.vk}, {2, s.vk}, {3, y.vk, true}, {4, screen.vk}, {5, best.vk}}));
    test_ok(vulkan.prepare()); test_ok(vulkan.run());
    auto level_zero = test_value(ZeBatch::create(both.ze, 1));
    test_ok(level_zero.add("rescore", kernel, {(n + 7) / 8, 1, 1}, {128, 1, 1},
                           {x.ze, w.ze, s.ze, y.ze, screen.ze, best.ze, ZeArg::u32(k), ZeArg::u32(n), ZeArg::f32(margin)}));
    test_ok(level_zero.prepare()); test_ok(level_zero.run());
    same_bits(y, n, "screen_rescore");
    uint32_t exact = 0;
    for (uint32_t i = 0; i < n; ++i) exact += std::isfinite(y.ze.data<float>()[i]);
    test_require(pick < 0 ? exact == 0 : exact > 0 && exact < n, "rescore should score some rows and mask others");
  }
}
}

int main(int argc, char** argv) {
  test_require(argc == 2, "usage: ze_parity_screen_test <module directory>");
  auto vk = test_value(VkDeviceContext::create(false));
  auto ze = test_value(ZeContext::create());
  const Both both{vk, *ze, argv[1]};
  screen(both);
  screen_rescore(both);
}

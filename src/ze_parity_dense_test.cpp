// The Level Zero exact batched projection against the Vulkan dense_prefill_simd kernel it replaces (the draft check's path).
// argv[1] is the directory of assembled Level Zero modules.
#include "qwen35_step.hpp"
#include "ze_parity.hpp"
#include <cmath>

namespace {
using namespace zero;
using namespace zero::parity;

// `name` is dense_exact (four tokens per group) or dense_exact8 (eight).
void dense_exact(const Both& both, const char* name, uint32_t per_group, uint32_t m, uint32_t live) {
  constexpr uint32_t k = 2048, n = 100, panels = k / 16;
  auto module = both.module(name);
  auto kernel = test_value(module.kernel(name));
  test_require(kernel.info().spill_bytes == 0, std::string(name) + " spills");
  std::mt19937 rng(800 + m);
  std::vector<uint32_t> words(size_t(n) * panels * 4), scales(size_t(n) * panels / 4);
  for (auto& w : words) w = rng();
  auto half = [&] { return uint32_t(rng() & 0x8000u) | ((8u + rng() % 8u) << 10) | (rng() & 0x3FFu); };
  for (auto& s : scales) s = half() | (half() << 16);
  Pair x(both, noise(size_t(m) * k, 810 + m, 3.f)), y(both, std::vector<float>(size_t(m) * n, 0.f));
  Words w(both, words), s(both, scales);
  const Qwen35Step step{0, live, 1e-6f, 1e7f};
  const Buffer vk_step = test_value(kernel_upload(both.vk, std::span<const Qwen35Step>(&step, 1)));
  auto ze_step = test_value(ZeBuffer::create(both.ze, sizeof step));
  std::memcpy(ze_step.mapped(), &step, sizeof step);
  auto vulkan = test_value(KernelBatch::create(both.vk, 1));
  test_ok(vulkan.add("dense", "dense_prefill_simd", {m, k, n, 1, 8}, {(n + 7) / 8, (m + 3) / 4, 1},
                     {{0, x.vk}, {1, w.vk}, {2, s.vk}, {3, y.vk, true}, {10, vk_step}}));
  test_ok(vulkan.prepare()); test_ok(vulkan.run());
  auto level_zero = test_value(ZeBatch::create(both.ze, 1));
  test_ok(level_zero.add("dense", kernel, {(n + 7) / 8, (m + per_group - 1) / per_group, 1}, {128, 1, 1},
                         {x.ze, w.ze, s.ze, y.ze, ze_step, ZeArg::u32(k), ZeArg::u32(n)}));
  test_ok(level_zero.prepare()); test_ok(level_zero.run());
  same_bits(y, size_t(m) * n, name);
  test_require(y.ze.data<float>()[size_t(live - 1) * n + 5] != 0.f, std::string(name) + " left a live row empty");
}
}

int main(int argc, char** argv) {
  test_require(argc == 2, "usage: ze_parity_dense_test <module directory>");
  auto vk = test_value(VkDeviceContext::create(false));
  auto ze = test_value(ZeContext::create());
  const Both both{vk, *ze, argv[1]};
  dense_exact(both, "dense_exact", 4, 4, 4);  // one tile: the draft check
  dense_exact(both, "dense_exact", 4, 4, 3);
  dense_exact(both, "dense_exact", 4, 8, 7);  // wider graphs, a partly live last tile
  dense_exact(both, "dense_exact8", 8, 8, 8);  // the wide draft check: one group of eight tokens
  dense_exact(both, "dense_exact8", 8, 8, 5);
  dense_exact(both, "dense_exact8", 8, 16, 11);
}

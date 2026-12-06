// The Level Zero BF16-split projection (dense_pack, dense_xmx, dense_fallback) against the Vulkan kernels it replaces (--exact prompts).
// argv[1] is the directory of assembled Level Zero modules.
#include "qwen35_step.hpp"
#include "ze_parity.hpp"
#include <bit>
#include <cmath>

namespace {
using namespace zero;
using namespace zero::parity;

void dense_xmx(const Both& both, uint32_t m, uint32_t live) {
  constexpr uint32_t k = 2048, n = 100, panels = k / 16, q8 = 8;
  std::mt19937 rng(900 + m);
  std::vector<uint32_t> words(size_t(n) * panels * 4), scales(size_t(n) * panels / 4);
  for (auto& w : words) w = rng();
  auto half = [&] { return uint32_t(rng() & 0x8000u) | ((8u + rng() % 8u) << 10) | (rng() & 0x3FFu); };
  for (auto& s : scales) s = half() | (half() << 16);
  auto activations = noise(size_t(m) * k, 910 + m, 3.f);
  // Rows 1 and 6 hold values the three slices cannot rebuild: a subnormal and a negative zero.
  activations[size_t(1) * k + 7] = std::bit_cast<float>(0x00000345u);
  if (m > 6) activations[size_t(6) * k + 100] = -0.0f;
  Pair x(both, activations), y(both, std::vector<float>(size_t(m) * n, 0.f)), fallback(both, std::vector<float>(size_t(m) * n, 0.f));
  Words w(both, words), s(both, scales), packed(both, std::vector<uint32_t>(m + 3ull * m * k / 2, 0));
  const Qwen35Step step{0, live, 1e-6f, 1e7f};
  const Buffer vk_step = test_value(kernel_upload(both.vk, std::span<const Qwen35Step>(&step, 1)));
  auto ze_step = test_value(ZeBuffer::create(both.ze, sizeof step));
  std::memcpy(ze_step.mapped(), &step, sizeof step);
  auto vulkan = test_value(KernelBatch::create(both.vk, 3));
  test_ok(vulkan.add("pack", "dense_input_pack", {m, k, 1, 1, q8}, {m, 1, 1}, {{0, x.vk}, {10, vk_step}, {15, packed.vk, true}}));
  test_ok(vulkan.add("xmx", "dense_prefill_xmx", {m, k, n, 1, q8}, {(m + 15) / 16, (n + 63) / 64, 1},
                     {{1, w.vk}, {2, s.vk}, {3, y.vk, true}, {10, vk_step}, {15, packed.vk}}));
  test_ok(vulkan.add("fallback", "dense_prefill_fallback", {m, k, n, 1, q8}, {(n + 7) / 8, 1, 1},
                     {{0, x.vk}, {1, w.vk}, {2, s.vk}, {3, fallback.vk, true}, {10, vk_step}, {15, packed.vk}}));
  test_ok(vulkan.prepare()); test_ok(vulkan.run());
  auto pack_module = both.module("dense_pack");
  auto pack_kernel = test_value(pack_module.kernel("dense_pack"));
  auto xmx_module = both.module("dense_xmx"), fallback_module = both.module("dense_fallback");
  auto xmx_kernel = test_value(xmx_module.kernel("dense_xmx")), fallback_kernel = test_value(fallback_module.kernel("dense_fallback"));
  auto level_zero = test_value(ZeBatch::create(both.ze, 3));
  Words zero_pack(both, std::vector<uint32_t>(m + 3ull * m * k / 2, 0));
  Pair ze_y(both, std::vector<float>(size_t(m) * n, 0.f)), ze_fallback(both, std::vector<float>(size_t(m) * n, 0.f));
  test_ok(level_zero.add("pack", pack_kernel, {m, 1, 1}, {128, 1, 1}, {x.ze, zero_pack.ze, ze_step, ZeArg::u32(m), ZeArg::u32(k)}));
  test_ok(level_zero.add("xmx", xmx_kernel, {(m + 15) / 16, (n + 127) / 128, 1}, {64, 1, 1},
                         {zero_pack.ze, w.ze, s.ze, ze_y.ze, ze_step, ZeArg::u32(m), ZeArg::u32(k), ZeArg::u32(n)}));
  test_ok(level_zero.add("fallback", fallback_kernel, {(n + 7) / 8, 1, 1}, {128, 1, 1},
                         {x.ze, w.ze, s.ze, ze_fallback.ze, ze_step, zero_pack.ze, ZeArg::u32(k), ZeArg::u32(n)}));
  test_ok(level_zero.prepare()); test_ok(level_zero.run());
  test_require(std::memcmp(packed.vk.mapped(), zero_pack.ze.mapped(), packed.vk.size()) == 0, "dense_pack: Level Zero differs from Vulkan");
  test_require(std::memcmp(y.vk.mapped(), ze_y.ze.mapped(), size_t(m) * n * 4) == 0, "dense_xmx: Level Zero differs from Vulkan");
  test_require(std::memcmp(fallback.vk.mapped(), ze_fallback.ze.mapped(), size_t(m) * n * 4) == 0, "dense_fallback: Level Zero differs from Vulkan");
  test_require(ze_y.ze.data<float>()[size_t(live - 1) * n + 5] != 0.f, "dense_xmx left a live row empty");
  test_require(ze_fallback.ze.data<float>()[size_t(1) * n + 5] != 0.f && ze_y.ze.data<float>()[size_t(1) * n + 5] == 0.f,
               "the flagged row was not routed to the FP32 fallback");
}
}

int main(int argc, char** argv) {
  test_require(argc == 2, "usage: ze_parity_densexmx_test <module directory>");
  auto vk = test_value(VkDeviceContext::create(false));
  auto ze = test_value(ZeContext::create());
  if (!vk.xmx_bfloat16_supported()) { std::puts("no BF16 matrix engine: skipped"); return 0; }
  const Both both{vk, *ze, argv[1]};
  dense_xmx(both, 16, 16);
  dense_xmx(both, 20, 19);  // a partly live second tile
  dense_xmx(both, 32, 25);
}

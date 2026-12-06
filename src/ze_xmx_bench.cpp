// Times the int8 matmul on Vulkan and Level Zero with the same inputs and shape (prefill sized by default).
// argv[1] is the module directory; optional argv[2..4] = tokens, k, n. Median of 20 runs after warm-up, GPU timestamps.
#include "non_moe_gpu.hpp"
#include "vk_device.hpp"
#include "ze_batch.hpp"
#include "ze_parity.hpp"
#include "test_support.hpp"
#include <algorithm>
#include <cstdlib>
#include <cstring>
#include <iostream>
#include <random>
#include <vector>

namespace {
using namespace zero;
struct Step { uint32_t position, count; float epsilon, rope_base; };

double median(std::vector<double> v) { std::sort(v.begin(), v.end()); return v[v.size() / 2]; }
}  // namespace

int main(int argc, char** argv) {
  test_require(argc >= 2, "usage: ze_xmx_bench <module directory> [tokens k n]");
  const uint32_t m = argc > 2 ? std::atoi(argv[2]) : 1024, k = argc > 3 ? std::atoi(argv[3]) : 4096, n = argc > 4 ? std::atoi(argv[4]) : 4096;
  // Optional argv[5..6]: output rows and tokens one Level Zero group covers (tile experiments; default 128 and 16).
  const uint32_t rows_per_group = argc > 5 ? std::atoi(argv[5]) : 128, tokens_per_group = argc > 6 ? std::atoi(argv[6]) : 16;
  auto vk = test_value(VkDeviceContext::create(false));
  auto ze = test_value(ZeContext::create());
  auto module = test_value(ZeModule::load(*ze, std::string(argv[1]) + "/q8_xmx.bin"));
  auto kernel = test_value(module.kernel("q8_xmx"));
  const uint32_t blocks = k / 32;
  std::mt19937 rng(7);
  std::vector<uint32_t> packed(size_t(m) * blocks + size_t(m) * k / 4), weights(size_t(n) * k / 4), scales(size_t(n) * blocks / 2);
  for (size_t i = 0; i < size_t(m) * blocks; ++i) packed[i] = 0x3c000000u | (rng() & 0x7fffffu);
  for (size_t i = size_t(m) * blocks; i < packed.size(); ++i) packed[i] = rng();
  if (const char* only = std::getenv("ZE_XMX_ONLY"))  // debugging aid: keep only this block's contribution (token scales of the others are zero)
    for (uint32_t b = 0; b < blocks; ++b) if (b != uint32_t(std::atoi(only))) for (uint32_t t = 0; t < m; ++t) packed[size_t(b) * m + t] = 0;
  for (auto& w : weights) w = rng();
  for (auto& s : scales) s = 0x30003000u | (rng() & 0x03ff03ffu);
  const Step step{0, m, 1e-6f, 1e7f};
  Buffer vk_step = test_value(kernel_upload(vk, std::span<const Step>(&step, 1)));
  Buffer vp = test_value(kernel_upload(vk, std::span<const uint32_t>(packed))), vw = test_value(kernel_upload(vk, std::span<const uint32_t>(weights))),
         vs = test_value(kernel_upload(vk, std::span<const uint32_t>(scales)));
  std::vector<float> zeros(size_t(m) * n, 0.f);
  Buffer vy = test_value(kernel_upload(vk, std::span<const float>(zeros)));
  auto make = [&](const auto& v) { auto b = test_value(ZeBuffer::create(*ze, v.size() * 4)); std::memcpy(b.mapped(), v.data(), v.size() * 4); return b; };
  auto zp = make(std::getenv("ZE_XMX_TILED") ? parity::tile_packed(packed, m, k) : packed), zw = make(weights), zs = make(scales), zy = make(zeros), zstep = test_value(ZeBuffer::create(*ze, sizeof step));
  std::memcpy(zstep.mapped(), &step, sizeof step);

  auto vulkan = test_value(KernelBatch::create(vk, 1));
  test_ok(vulkan.add("xmx", "qwen35_q8_xmx", {m, k, n, 1, 1}, {(m + 15) / 16, (n + 63) / 64, 1},
                     {{0, vp}, {1, vw}, {2, vs}, {3, vy, true}, {10, vk_step}}));
  test_ok(vulkan.prepare());
  auto level_zero = test_value(ZeBatch::create(*ze, 1));
  test_ok(level_zero.add("xmx", kernel, {(m + tokens_per_group - 1) / tokens_per_group, (n + rows_per_group - 1) / rows_per_group, 1}, {64, 1, 1}, {zp, zw, zs, zy, zstep, ZeArg::u32(m), ZeArg::u32(k), ZeArg::u32(n)}));
  test_ok(level_zero.prepare());
  std::vector<double> vk_ms, ze_ms;
  for (int i = 0; i < 25; ++i) {
    test_ok(vulkan.run(true)); test_ok(level_zero.run(true));
    if (i < 5) continue;  // warm-up
    vk_ms.push_back(test_value(vulkan.timings()).dispatch_ms[0]);
    ze_ms.push_back(test_value(level_zero.timings()).dispatch_ms[0]);
  }
  if (std::getenv("ZE_XMX_DIFF")) {  // debugging aid: did the kernel write outside its output buffer?
    const auto same_as = [](const auto& buf, const auto& host) { return std::memcmp(buf.mapped(), host.data(), host.size() * 4) == 0; };
    const auto tiled = std::getenv("ZE_XMX_TILED") ? parity::tile_packed(packed, m, k) : packed;
    std::cout << "  inputs intact: activations " << same_as(zp, tiled) << " weights " << same_as(zw, weights) << " scales " << same_as(zs, scales) << "\n";
  }
  const bool same = std::memcmp(vy.mapped(), zy.mapped(), size_t(m) * n * 4) == 0;
  const double ops = 2.0 * m * k * n;
  if (!same && std::getenv("ZE_XMX_DIFF")) {  // debugging aid: first differing outputs (row = token, column = weight row)
    const float *a = static_cast<const float*>(vy.mapped()), *b = static_cast<const float*>(zy.mapped());
    size_t count = 0, shown = 0;
    for (size_t i = 0; i < size_t(m) * n; ++i) if (std::memcmp(a + i, b + i, 4) != 0) { ++count; if (shown++ < 200000) std::cout << "  [" << i / n << "][" << i % n << "] vulkan " << a[i] << " ze " << b[i] << "\n"; }
    size_t cell[4] = {0, 0, 0, 0};  // differing outputs by token tile (rows 0-7, 8-15, ...) parity and column tile
    for (size_t i = 0; i < size_t(m) * n; ++i) if (std::memcmp(a + i, b + i, 4) != 0) ++cell[((i / n / 8) % 2) * 2 + (i % n / 8) % 2];
    if (std::getenv("ZE_XMX_ROW")) { size_t r = std::atoi(std::getenv("ZE_XMX_ROW")); for (size_t c = 0; c < 16; ++c) std::cout << "  row " << r << " col " << c << " vulkan " << a[r * n + c] << " ze " << b[r * n + c] << "\n"; }
    if (const char* only = std::getenv("ZE_XMX_ONLY"); only && std::getenv("ZE_XMX_ROW")) {  // host dot of the kept block for the printed row
      const size_t r = std::atoi(std::getenv("ZE_XMX_ROW")), blk = std::atoi(only);
      for (size_t c = 0; c < 16; ++c) {
        long dot = 0;
        for (size_t i = 0; i < 32; ++i) dot += long(int8_t(reinterpret_cast<const uint8_t*>(&packed[size_t(m) * blocks + r * k / 4])[blk * 32 + i])) * long(int8_t(reinterpret_cast<const uint8_t*>(&weights[c * k / 4])[blk * 32 + i]));
        std::cout << "  host dot row " << r << " col " << c << " = " << dot << "\n";
      }
    }
    std::cout << "  differing by (t,c): t0c0 " << cell[0] << " t0c1 " << cell[1] << " t1c0 " << cell[2] << " t1c1 " << cell[3] << "\n";
    std::cout << "  " << count << " of " << size_t(m) * n << " outputs differ\n";
  }
  std::cout << "int8 matmul m=" << m << " k=" << k << " n=" << n << "\n"
            << "  Vulkan      " << median(vk_ms) << " ms  " << ops / median(vk_ms) / 1e9 << " Tops/s\n"
            << "  Level Zero  " << median(ze_ms) << " ms  " << ops / median(ze_ms) / 1e9 << " Tops/s  (outputs " << (same ? "identical" : "DIFFER") << ")\n";
}

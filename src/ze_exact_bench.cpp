// Times the batched FP32 projection (dense_exact / dense_exact8) of two module directories on the same inputs, outputs compared bit for bit.
// usage: ze_exact_bench BASE_DIR CANDIDATE_DIR KERNEL n k tokens per_group_base per_group_candidate [candidate_kernel=KERNEL [rows_per_group_candidate=8]]
#include "test_support.hpp"
#include "qwen35_step.hpp"
#include "ze_batch.hpp"
#include <algorithm>
#include <cstdlib>
#include <cstring>
#include <iostream>
#include <random>
#include <vector>

using namespace zero;
namespace {
struct Run { ZeBuffer y; double ms = 0; };
Run run(ZeContext& ze, const std::string& dir, const std::string& kernel_name, uint32_t per_group, uint32_t rows_per_group, uint32_t m, const ZeBuffer& x, const ZeBuffer& words,
        const ZeBuffer& scales, const ZeBuffer& step, uint32_t n, uint32_t k) {
  auto module = test_value(ZeModule::load(ze, dir + "/" + kernel_name + ".bin"));
  auto kernel = test_value(module.kernel(kernel_name));
  Run out{test_value(ZeBuffer::create(ze, size_t(m) * n * 4)), 0};
  auto batch = test_value(ZeBatch::create(ze, 1));
  test_ok(batch.add("exact", kernel, {(n + rows_per_group - 1) / rows_per_group, (m + per_group - 1) / per_group, 1}, {128, 1, 1},
                    {x, words, scales, out.y, step, ZeArg::u32(k), ZeArg::u32(n)}));
  test_ok(batch.prepare());
  std::vector<double> ms;
  for (int i = 0; i < 25; ++i) {
    test_ok(batch.run(true));
    if (i >= 5) ms.push_back(test_value(batch.timings()).dispatch_ms[0]);
  }
  std::ranges::sort(ms);
  out.ms = ms[ms.size() / 2];
  return out;
}
}

int main(int argc, char** argv) {
  if (argc < 9) { std::cerr << "usage: ze_exact_bench BASE_DIR CANDIDATE_DIR KERNEL n k tokens per_group_base per_group_candidate [candidate_kernel]\n"; return 2; }
  const std::string name = argv[3], candidate_name = argc > 9 ? argv[9] : name;
  const uint32_t rows = argc > 10 ? std::atoi(argv[10]) : 8;  // output rows per group of the candidate
  const uint32_t n = std::atoi(argv[4]), k = std::atoi(argv[5]), m = std::atoi(argv[6]), base_group = std::atoi(argv[7]), candidate_group = std::atoi(argv[8]);
  auto ze = test_value(ZeContext::create());
  std::mt19937 rng(5);
  const size_t panels = k / 16, word_count = size_t(n) * panels * 4, scale_count = size_t(n) * panels / 4;
  auto staged = [&](size_t bytes, auto fill) {
    auto device = test_value(ZeBuffer::create(*ze, bytes, ZeMemory::device));
    auto stage = test_value(ZeBuffer::create(*ze, bytes));
    fill(stage.data<uint32_t>());
    test_ok(ze->copy(device.mapped(), stage.mapped(), bytes));
    return device;
  };
  auto half = [&] { return uint32_t(rng() & 0x8000u) | ((8u + rng() % 8u) << 10) | (rng() & 0x3FFu); };  // finite halves
  auto words = staged(word_count * 4, [&](uint32_t* p) { for (size_t i = 0; i < word_count; ++i) p[i] = uint32_t(rng()); });
  auto scales = staged(scale_count * 4, [&](uint32_t* p) { for (size_t i = 0; i < scale_count; ++i) p[i] = half() | (half() << 16); });
  auto x = test_value(ZeBuffer::create(*ze, size_t(m) * k * 4));
  for (size_t i = 0; i < size_t(m) * k; ++i) x.data<float>()[i] = float(int(rng() % 2001) - 1000) / 331.0f;
  auto step = test_value(ZeBuffer::create(*ze, sizeof(Qwen35Step)));
  *step.data<Qwen35Step>() = Qwen35Step{0, m, 1e-6f, 1e7f};
  const auto base = run(*ze, argv[1], name, base_group, 8, m, x, words, scales, step, n, k);
  const auto candidate = run(*ze, argv[2], candidate_name, candidate_group, rows, m, x, words, scales, step, n, k);
  const double bytes = double(word_count + scale_count) * 4;
  const bool same = std::memcmp(base.y.mapped(), candidate.y.mapped(), size_t(m) * n * 4) == 0;
  std::cout << n << "x" << k << " m=" << m << ": base " << base.ms << " ms (" << bytes / base.ms / 1e6 << " GB/s), candidate " << candidate.ms << " ms ("
            << bytes / candidate.ms / 1e6 << " GB/s), outputs " << (same ? "identical" : "DIFFER") << "\n";
  return same ? 0 : 1;
}

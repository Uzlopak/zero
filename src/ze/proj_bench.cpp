// Times the single-token Q8_0 projection (dense_proj_q8) of two module directories on the same inputs and checks their outputs bit for bit.
// usage: ze_proj_bench BASE_DIR CANDIDATE_DIR n k [rows_per_group_of_candidate=8]. Weights and scales live in device memory, as in the model.
#include "core/test_support.hpp"
#include "ze/batch.hpp"
#include <algorithm>
#include <bit>
#include <cstring>
#include <iostream>
#include <random>
#include <vector>

using namespace zero;
namespace {
struct Run { ZeBuffer y; double ms = 0; };
Run run(ZeContext& ze, const std::string& dir, uint32_t groups, const ZeBuffer& x, const ZeBuffer& words, const ZeBuffer& scales, uint32_t n, uint32_t k) {
  auto module = test_value(ZeModule::load(ze, dir + "/dense_proj_q8.bin"));
  auto kernel = test_value(module.kernel("dense_proj_q8"));
  Run out{test_value(ZeBuffer::create(ze, size_t(n) * 4)), 0};
  auto batch = test_value(ZeBatch::create(ze, 1));
  test_ok(batch.add("proj", kernel, {groups, 1, 1}, {128, 1, 1}, {x, words, scales, out.y, ZeArg::u32(k), ZeArg::u32(n)}));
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
  if (argc < 5) { std::cerr << "usage: ze_proj_bench BASE_DIR CANDIDATE_DIR n k [rows_per_group]\n"; return 2; }
  const uint32_t n = test_value(parse_number<uint32_t>(argv[3], "n")), k = test_value(parse_number<uint32_t>(argv[4], "k"));
  const uint32_t rows = argc > 5 ? test_value(parse_number<uint32_t>(argv[5], "rows_per_group")) : 8;
  auto ze = test_value(ZeContext::create());
  std::mt19937 rng(7);
  const size_t panels = k / 16, word_count = size_t(n) * panels * 4, scale_count = size_t(n) * panels / 4;
  auto staged = [&](size_t bytes, auto fill) {
    auto device = test_value(ZeBuffer::create(*ze, bytes, ZeMemory::device));
    auto stage = test_value(ZeBuffer::create(*ze, bytes));
    fill(stage.data<uint32_t>());
    test_ok(ze->copy(device.mapped(), stage.mapped(), bytes));
    return device;
  };
  auto half = [&] { return uint32_t((rng() & 0x8000u) | ((8u + rng() % 8u) << 10) | (rng() & 0x3FFu)); };  // finite halves
  auto words = staged(word_count * 4, [&](uint32_t* p) { for (size_t i = 0; i < word_count; ++i) p[i] = uint32_t(rng()); });
  auto scales = staged(scale_count * 4, [&](uint32_t* p) { for (size_t i = 0; i < scale_count; ++i) p[i] = half() | (half() << 16); });
  auto x = test_value(ZeBuffer::create(*ze, size_t(k) * 4));
  for (uint32_t i = 0; i < k; ++i) x.data<float>()[i] = float(int(rng() % 2001) - 1000) / 331.0f;
  const auto base = run(*ze, argv[1], (n + 7) / 8, x, words, scales, n, k);
  const auto candidate = run(*ze, argv[2], (n + rows - 1) / rows, x, words, scales, n, k);
  const double bytes = double(word_count + scale_count) * 4;
  const bool same = std::memcmp(base.y.mapped(), candidate.y.mapped(), size_t(n) * 4) == 0;
  std::cout << n << "x" << k << ": base " << base.ms << " ms (" << bytes / base.ms / 1e6 << " GB/s), candidate " << candidate.ms << " ms ("
            << bytes / candidate.ms / 1e6 << " GB/s), outputs " << (same ? "identical" : "DIFFER") << "\n";
  return same ? 0 : 1;
}

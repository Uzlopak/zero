// Times the 2-bit draft screen of two module directories on the same inputs and checks their outputs bit for bit.
// usage: ze_screen_bench BASE_DIR CANDIDATE_DIR n k [rows_per_group=128]. Each directory supplies screen_pack and screen.
#include "core/test_support.hpp"
#include "ze/batch.hpp"
#include <algorithm>
#include <cstring>
#include <iostream>
#include <random>
#include <vector>

using namespace zero;
namespace {
struct Run { ZeBuffer y; double ms = 0; };
Run run(ZeContext& ze, const std::string& dir, uint32_t groups, const ZeBuffer& x, const ZeBuffer& codes, const ZeBuffer& steps, uint32_t n, uint32_t k) {
  // Packing is outside the timer. Each version must see the same FP32 vector
  // in its own DPAS byte order, including when comparing across layout changes.
  const uint32_t blocks = k / 32;
  auto packed = test_value(ZeBuffer::create(ze, size_t(blocks) * 36, ZeMemory::device));
  auto pack_module = test_value(ZeModule::load(ze, dir + "/screen_pack.bin"));
  auto pack = test_value(pack_module.kernel("screen_pack"));
  auto prepare = test_value(ZeBatch::create(ze, 1));
  test_ok(prepare.add("screen pack", pack, {(blocks + 127) / 128, 1, 1}, {128, 1, 1}, {x, packed, ZeArg::u32(blocks)}));
  test_ok(prepare.prepare());
  test_ok(prepare.run());
  auto module = test_value(ZeModule::load(ze, dir + "/screen.bin"));
  auto kernel = test_value(module.kernel("screen"));
  Run out{test_value(ZeBuffer::create(ze, size_t(n) * 4)), 0};
  auto best = test_value(ZeBuffer::create(ze, 8, ZeMemory::device));
  auto batch = test_value(ZeBatch::create(ze, 1));
  test_ok(batch.add("screen", kernel, {groups, 1, 1}, {128, 1, 1}, {packed, codes, steps, out.y, ZeArg::u32(k), ZeArg::u32(n), best}));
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
  if (argc < 5) { std::cerr << "usage: ze_screen_bench BASE_DIR CANDIDATE_DIR n k [rows_per_group|--pair]\n"; return 2; }
  const uint32_t n = test_value(parse_number<uint32_t>(argv[3], "n")), k = test_value(parse_number<uint32_t>(argv[4], "k"));
  const uint32_t rows = argc > 5 && std::string_view(argv[5])!="--pair" ? test_value(parse_number<uint32_t>(argv[5], "rows_per_group")) : 128, blocks = k / 32;
  const auto refuse = [](const char* why) { std::cerr << "ze_screen_bench: " << why << "\n"; return 2; };
  if (!n) return refuse("n must be at least 1");
  if (!k || k % 32) return refuse("k must be a positive multiple of 32");  // the kernel reads k / 32 blocks
  if (!rows) return refuse("rows_per_group must be at least 1");
  auto ze = test_value(ZeContext::create());
  std::mt19937 rng(11);
  const size_t tiles = (size_t(n) + 15) / 16, code_words = tiles * blocks * 16 * 2, step_words = tiles * blocks * 16 / 2;
  auto staged = [&](size_t words, auto fill) {
    auto device = test_value(ZeBuffer::create(*ze, words * 4, ZeMemory::device));
    auto stage = test_value(ZeBuffer::create(*ze, words * 4));
    fill(stage.data<uint32_t>());
    test_ok(ze->copy(device.mapped(), stage.mapped(), words * 4));
    return device;
  };
  auto half = [&] { return uint32_t((rng() & 0x8000u) | ((8u + rng() % 8u) << 10) | (rng() & 0x3FFu)); };  // finite halves
  auto codes = staged(code_words, [&](uint32_t* p) { for (size_t i = 0; i < code_words; ++i) p[i] = uint32_t(rng()); });
  auto steps = staged(step_words, [&](uint32_t* p) { for (size_t i = 0; i < step_words; ++i) p[i] = half() | (half() << 16); });
  auto x = staged(k, [&](uint32_t* p) {
    for (uint32_t i = 0; i < k; ++i) {
      const float value = float(int(rng() % 2049) - 1024) / 1024.f;
      std::memcpy(&p[i], &value, sizeof(value));
    }
  });
  const auto groups = [n](uint32_t per) { return uint32_t((uint64_t(n) + per - 1) / per); };
  if (argc>5 && std::string_view(argv[5])=="--pair") {
    if (k%256) return refuse("paired screen needs whole Q6_K blocks");
    const auto random_words=[&](uint32_t* p) {
      for (size_t i=0;i<blocks*9;++i) p[i]=i<blocks?0x3c000000u+uint32_t(rng()%65536):uint32_t(rng());
    };
    auto a=staged(blocks*9,random_words),b=staged(blocks*9,random_words);
    auto solo_module=test_value(ZeModule::load(*ze,std::string(argv[1])+"/screen.bin"));
    auto pair_module=test_value(ZeModule::load(*ze,std::string(argv[2])+"/screen_pair.bin"));
    auto solo=test_value(solo_module.kernel("screen")),pair=test_value(pair_module.kernel("screen_pair"));
    auto separate=test_value(ZeBatch::create(*ze,2)),shared=test_value(ZeBatch::create(*ze,1));
    const auto output=[&]{return test_value(ZeBuffer::create(*ze,n*4,ZeMemory::device));};
    auto left=output(),right=output(),ya=output(),yb=output();
    auto best=test_value(ZeBuffer::create(*ze,16,ZeMemory::device));
    const auto u=ZeArg::u32;
    test_ok(separate.add("a",solo,{groups(128),1,1},{128,1,1},{a,codes,steps,left,u(k),u(n),best}));
    test_ok(separate.add("b",solo,{groups(128),1,1},{128,1,1},{b,codes,steps,right,u(k),u(n),ZeArg(best,8)}));
    test_ok(shared.add("pair",pair,{groups(128),1,1},{128,1,1},{a,codes,steps,ya,u(k),u(n),b,yb,a,b,u(0),best,ZeArg(best,8)}));
    test_ok(separate.prepare());test_ok(shared.prepare());
    test_ok(separate.run());test_ok(shared.run());
    std::vector<uint32_t> want(n),got(n);
    for (auto [ref,trial]:{std::pair{&left,&ya},std::pair{&right,&yb}}) {
      test_ok(ze->copy(want.data(),ref->mapped(),n*4));test_ok(ze->copy(got.data(),trial->mapped(),n*4));
      test_require(want==got,"paired scores differ");
    }
    std::vector<double> times[2];
    for (int i=0;i<24;++i) for (int arm:{i%2,1-i%2}) {
      auto& batch=arm?shared:separate;
      test_ok(batch.run(true));
      const auto elapsed=test_value(batch.timings());
      if (i>=4) times[arm].push_back(elapsed.dispatch_ms[0]+(arm?0:elapsed.dispatch_ms[1]));
    }
    for (auto& arm:times) std::ranges::sort(arm);
    std::cout<<"two screens "<<times[0][10]<<" ms, paired "<<times[1][10]<<" ms, outputs identical\n";
    return 0;
  }
  const auto base = run(*ze, argv[1], groups(128), x, codes, steps, n, k);
  const auto candidate = run(*ze, argv[2], groups(rows), x, codes, steps, n, k);
  const double bytes = double(code_words + step_words) * 4;
  const bool same = std::memcmp(base.y.mapped(), candidate.y.mapped(), size_t(n) * 4) == 0;
  std::cout << n << "x" << k << ": base " << base.ms << " ms (" << bytes / base.ms / 1e6 << " GB/s), candidate " << candidate.ms << " ms ("
            << bytes / candidate.ms / 1e6 << " GB/s), outputs " << (same ? "identical" : "DIFFER") << "\n";
  return same ? 0 : 1;
}

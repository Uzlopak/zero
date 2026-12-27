// vbench BASE_DIR [DIR[@GROUP]...]: q8_xmx_verify at the engine's verify shapes, 16 dispatches a batch, each with its own
// weights (sets rotate past the caches). Compares every directory's output bits with BASE_DIR and prints us per dispatch.
// ROUNDS (30), SHAPES (KxN,...), LIVE (5), CHECK_ONLY=1, CACHED=1 (one weight matrix for all dispatches).
// The tuner's timing program (`vbench` above). check.cpp covers more; this one has SHAPES, LIVE and CACHED.
// Build from the repository root, after the engine is built (run under the GPU locks):
//   g++ -std=gnu++23 -fno-exceptions -O2 -Isrc studio/q8_xmx_verify/back-to-back/bench.cpp -o build/q8_xmx_verify_vbench \
//     -Wl,--start-group build/libqwen4_ze.a build/libzero_ze.a build/libzero_core.a build/librapidyaml.a \
//     build/libsimdjson.a -Wl,--end-group -lze_loader -lpthread
#include "format/q8_codec.hpp"
#include "layers/dense.hpp"
#include "runner/kernel.hpp"
#include "ze/batch.hpp"
#include <algorithm>
#include <cstdlib>
#include <cstring>
#include <format>
#include <iostream>
#include <random>
#include <string>
#include <vector>

namespace {
using namespace zero;
uint32_t layers = 48;
constexpr uint32_t m = 8;
constexpr size_t working_set = 96u << 20, guard_words = 32;
constexpr uint32_t guard = 0xa5a5a5a5u;
struct Shape { uint32_t k, n; };

[[nodiscard]] Result<ZeBuffer> device(ZeContext& ctx, size_t bytes) {
  return ZeBuffer::create(ctx, bytes, ZeMemory::device_unfilled);
}
template<class T> [[nodiscard]] Result<ZeBuffer> upload(ZeContext& ctx, const std::vector<T>& data) {
  ZERO_ASSIGN(buffer, device(ctx, data.size() * sizeof(T)));
  ZERO_CHECK(ctx.copy(buffer.mapped(), data.data(), buffer.size()));
  return buffer;
}
struct Fixture { ZeBuffer words, scales, input, step; size_t word_stride, scale_stride; uint32_t sets; };

[[nodiscard]] Result<Fixture> fixture(ZeContext& ctx, const char* dir, uint32_t k, uint32_t n, bool cached) {
  std::mt19937 rng(61 + k + n);
  const size_t blocks = size_t(k) * n / 32, raw_stride = blocks * 34;
  const uint32_t sets = cached ? 1u : uint32_t(std::max<size_t>(2, (working_set + layers * raw_stride - 1) / (layers * raw_stride)));
  const uint32_t matrices = cached ? 1u : sets * layers;
  std::vector<uint8_t> raw(size_t(matrices) * raw_stride);
  for (auto& b : raw) b = uint8_t(rng());
  for (size_t block = 0; block < raw.size() / 34; ++block) {
    const _Float16 d = _Float16(0.001f * float(1 + rng() % 3));
    std::memcpy(raw.data() + block * 34, &d, 2);
  }
  ZERO_ASSIGN(packed, pack_q8_tiles(raw, k));
  ZERO_ASSIGN(words, upload(ctx, packed.payload));
  ZERO_ASSIGN(scales, upload(ctx, packed.scales));
  std::vector<float> x(size_t(k) * m);
  for (auto& value : x) value = float(int(rng() % 2001) - 1000) / 1000.f;
  ZERO_ASSIGN(src, upload(ctx, x));
  ZERO_ASSIGN(input, device(ctx, size_t(m) * k * 68 / 32));
  ZERO_ASSIGN(step, upload(ctx, std::vector<uint32_t>{0, m, 0, 0}));
  ZERO_ASSIGN(pack, Qwen4ZeKernel::load(ctx, dir, "q16_pack"));
  ZERO_ASSIGN(batch, ZeBatch::create(ctx, 1));
  const auto u = ZeArg::u32;
  ZERO_CHECK(ctx.fill_zero(input.mapped(), input.size()));
  ZERO_CHECK(batch.add("pack", pack.kernel, {qwen4_pack_groups(m, k), 1, 1}, {128, 1, 1},
                       {src, src, input, step, u(m), u(k), u(5)}));
  ZERO_CHECK(batch.prepare()); ZERO_CHECK(batch.run());
  return Fixture{std::move(words), std::move(scales), std::move(input), std::move(step), blocks * 32, blocks * 2, sets};
}

struct Arm { std::string name; Qwen4ZeKernel kernel; ZeBuffer output; std::vector<ZeBatch> batches; };

[[nodiscard]] Result<Arm> make_arm(ZeContext& ctx, const std::string& spec, const Fixture& f, const Shape& s,
                                   uint32_t live, bool cached) {
  const size_t at = spec.find('@');
  const std::string dir = spec.substr(0, at);
  uint32_t group = 32;
  if (at != std::string::npos) { ZERO_ASSIGN(g, parse_number<uint32_t>(std::string_view(spec).substr(at + 1), "group")); group = g; }
  ZERO_ASSIGN(kernel, Qwen4ZeKernel::load(ctx, dir.c_str(), "q8_xmx_verify"));
  const auto& info = kernel.kernel.info();
  if (info.subgroup_size != 8 || info.spill_bytes || info.private_bytes)
    return failure("q8_xmx_verify must be SIMD8 without spills or private memory", ErrorCode::validation);
  ZERO_ASSIGN(output, device(ctx, (size_t(layers) * m * s.n + guard_words) * 4));
  std::vector<ZeBatch> batches;
  batches.reserve(f.sets);
  for (uint32_t set = 0; set < f.sets; ++set) {
    ZERO_ASSIGN(batch, ZeBatch::create(ctx, layers));
    for (uint32_t i = 0; i < layers; ++i) {
      const size_t index = cached ? 0 : size_t(set) * layers + i;
      ZERO_CHECK(batch.add("q8_xmx_verify", kernel.kernel, {(s.n + group - 1) / group, 1, 1}, {group, 1, 1},
                           {f.input, ZeArg(f.words, index * f.word_stride), ZeArg(f.scales, index * f.scale_stride),
                            ZeArg(output, size_t(i) * m * s.n * 4), f.step, ZeArg::u32(live), ZeArg::u32(s.k),
                            ZeArg::u32(s.n)}));
    }
    ZERO_CHECK(batch.prepare());
    batches.push_back(std::move(batch));
  }
  return Arm{spec, std::move(kernel), std::move(output), std::move(batches)};
}

[[nodiscard]] Result<std::vector<uint32_t>> run_once(ZeContext& ctx, Arm& a, uint32_t set) {
  std::vector<uint32_t> out(a.output.size() / 4, guard);
  ZERO_CHECK(ctx.copy(a.output.mapped(), out.data(), a.output.size()));
  ZERO_CHECK(a.batches[set].run());
  ZERO_CHECK(ctx.copy(out.data(), a.output.mapped(), a.output.size()));
  return out;
}

[[nodiscard]] Status shape(ZeContext& ctx, int argc, char** argv, const Shape& s, uint32_t live, uint32_t rounds,
                           bool check_only, bool cached) {
  ZERO_ASSIGN(f, fixture(ctx, argv[1], s.k, s.n, cached));
  std::vector<Arm> arms;
  for (int i = 1; i < argc; ++i) {
    ZERO_ASSIGN(a, make_arm(ctx, argv[i], f, s, live, cached));
    arms.push_back(std::move(a));
  }
  std::vector<bool> ok(arms.size(), true);
  for (uint32_t set = 0; set < f.sets; ++set) {
    ZERO_ASSIGN(want, run_once(ctx, arms[0], set));
    if (want.back() != guard || want[0] == guard) return failure("baseline wrote nothing or past y");
    for (size_t a = 1; a < arms.size(); ++a) {
      if (!ok[a]) continue;
      ZERO_ASSIGN(got, run_once(ctx, arms[a], set));
      if (got != want) {
        size_t wrong = 0, first = 0;
        for (size_t i = got.size(); i-- > 0;) if (got[i] != want[i]) { ++wrong; first = i; }
        std::cout << std::format("{}x{} live {} {}: WRONG {} words, first {} ({:08x} for {:08x})\n", s.k, s.n, live,
                                 arms[a].name, wrong, first, got[first], want[first]);
        ok[a] = false;
      }
    }
  }
  if (check_only) {
    for (size_t a = 1; a < arms.size(); ++a)
      if (ok[a]) std::cout << std::format("{}x{} live {} {}: same bits ({} sets)\n", s.k, s.n, live, arms[a].name, f.sets);
    return {};
  }
  std::vector<std::vector<double>> per(arms.size()), ratio(arms.size());
  for (uint32_t r = 0; r < rounds + 3; ++r) {
    std::vector<double> total(arms.size(), 0.0);
    for (size_t j = 0; j < arms.size(); ++j) {
      const size_t a = (j + r) % arms.size();
      const uint32_t set = uint32_t((size_t(r) * arms.size() + j) % f.sets);
      ZERO_CHECK(arms[a].batches[set].run(true));
      ZERO_ASSIGN(times, arms[a].batches[set].timings());
      if (r < 3) continue;
      for (uint32_t i = 0; i < layers; ++i) { per[a].push_back(times.dispatch_ms[i] * 1000); total[a] += times.dispatch_ms[i]; }
    }
    if (r < 3) continue;
    for (size_t a = 0; a < arms.size(); ++a) ratio[a].push_back(total[0] / total[a]);
  }
  for (size_t a = 0; a < arms.size(); ++a) {
    if (std::getenv("DUMP")) {
      std::cout << "  by index:";
      for (uint32_t i = 0; i < layers; ++i) {
        std::vector<double> col;
        for (size_t j = i; j < per[a].size(); j += layers) col.push_back(per[a][j]);
        std::sort(col.begin(), col.end());
        std::cout << std::format(" {:.1f}", col[col.size() / 2]);
      }
      std::cout << "\n";
    }
    auto v = per[a];
    std::sort(v.begin(), v.end());
    auto q = ratio[a];
    std::sort(q.begin(), q.end());
    std::string name = arms[a].name;
    if (const auto p = name.rfind('/'); p != std::string::npos) name = name.substr(p + 1);
    const double bytes = double(s.k) * s.n * 17 / 16;
    std::cout << std::format("{:4}x{:<5} l{} {:34} {:8.2f} us {:5.1f} GB/s  speed {:.3f}x (q1 {:.3f}, q3 {:.3f}){}\n",
                             s.k, s.n, live, name, v[v.size() / 2], bytes / v[v.size() / 2] / 1000,
                             q[q.size() / 2], q[q.size() / 4], q[q.size() * 3 / 4], ok[a] ? "" : "  WRONG");
  }
  return {};
}

[[nodiscard]] Status run(int argc, char** argv) {
  if (argc < 2) return failure("usage: vbench BASE_DIR [DIR[@GROUP]...]");
  if (const char* n = std::getenv("LAYERS")) { ZERO_ASSIGN(v, parse_number<uint32_t>(n, "LAYERS")); layers = v; }
  const char* r = std::getenv("ROUNDS");
  const char* only = std::getenv("SHAPES");
  const char* lv = std::getenv("LIVE");
  const bool check_only = std::getenv("CHECK_ONLY") != nullptr, cached = std::getenv("CACHED") != nullptr;
  uint32_t rounds = 30;
  if (r) { ZERO_ASSIGN(v, parse_number<uint32_t>(r, "ROUNDS")); rounds = v; }
  ZERO_ASSIGN(ctx, ZeContext::create());
  std::string lives = lv ? lv : "5";
  std::string list = only ? only : "2048x512,512x2048,4096x2048,2048x8192";
  for (size_t la = 0; la < lives.size();) {
    const size_t le = std::min(lives.find(',', la), lives.size());
    ZERO_ASSIGN(live, parse_number<uint32_t>(std::string_view(lives).substr(la, le - la), "live"));
    la = le + 1;
    for (size_t at = 0; at < list.size();) {
      const size_t end = std::min(list.find(',', at), list.size()), x = list.find('x', at);
      if (x >= end) return failure("SHAPES: expected KxN");
      ZERO_ASSIGN(k, parse_number<uint32_t>(std::string_view(list).substr(at, x - at), "k"));
      ZERO_ASSIGN(n, parse_number<uint32_t>(std::string_view(list).substr(x + 1, end - x - 1), "n"));
      ZERO_CHECK(shape(*ctx, argc, argv, Shape{k, n}, live, rounds, check_only, cached));
      at = end + 1;
    }
  }
  return {};
}
} // namespace
int main(int argc, char** argv) {
  const auto status = run(argc, argv);
  if (!status) std::cerr << "vbench: " << status.error().message << '\n';
  return status ? 0 : 1;
}

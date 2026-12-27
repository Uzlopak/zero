// q8_xmx_verify variants against a base: bits, 4 GiB boundaries, and times alone, after a gap, back to back and mixed
// with other shapes. The reviewer's program; `rv` below is its binary. Each DIR holds one q8_xmx_verify.bin.
// Build from the repository root, after the engine is built (run under the GPU locks):
//   g++ -std=gnu++23 -fno-exceptions -O2 -Isrc studio/q8_xmx_verify/back-to-back/check.cpp -o build/q8_xmx_verify_rv \
//     -Wl,--start-group build/libqwen4_ze.a build/libzero_ze.a build/libzero_core.a build/librapidyaml.a \
//     build/libsimdjson.a -Wl,--end-group -lze_loader -lpthread
//   rv bits KxN[,..] LIVE BASE DIR...          same bits as BASE at plain places, BASE and DIR compared
//   rv cross KxN LIVE BASE DIR...              each buffer across a 4 GiB boundary at many splits and view offsets
//   rv time MODE KxN[,..] ROUNDS DIR...        MODE alone | gap | b2b | mixed | trio; LIVE is 5
#include "format/q8_codec.hpp"
#include "layers/dense.hpp"
#include "runner/kernel.hpp"
#include "ze/batch.hpp"
#include "ze/boundary.hpp"
#include <algorithm>
#include <chrono>
#include <cstring>
#include <format>
#include <iostream>
#include <memory>
#include <random>
#include <string>
#include <thread>
#include <vector>

namespace {
using namespace zero;
constexpr uint32_t guard = 0xa5a5a5a5u;
constexpr size_t slack = 4096, guard_words = 64;
struct Shape { uint32_t k, n; };
const auto u = [](uint32_t v) { return ZeArg::u32(v); };

struct Data { std::vector<uint8_t> words, weights, scales; };

[[nodiscard]] Result<ZeBuffer> device(ZeContext& ctx, size_t bytes) {
  return ZeBuffer::create(ctx, bytes, ZeMemory::device_unfilled);
}
[[nodiscard]] Result<ZeBuffer> upload(ZeContext& ctx, const std::vector<uint8_t>& data) {
  ZERO_ASSIGN(buffer, device(ctx, data.size()));
  ZERO_CHECK(ctx.copy(buffer.mapped(), data.data(), data.size()));
  return buffer;
}

[[nodiscard]] Result<Data> make(ZeContext& ctx, const char* dir, const Shape& s, uint32_t matrices) {
  std::mt19937 rng(7 + s.k * 3 + s.n);
  const size_t blocks = size_t(s.k) * s.n / 32, raw_stride = blocks * 34;
  std::vector<uint8_t> raw(size_t(matrices) * raw_stride);
  for (auto& b : raw) b = uint8_t(rng());
  for (size_t block = 0; block < raw.size() / 34; ++block) {
    const _Float16 d = _Float16(0.001f * float(1 + rng() % 7));
    std::memcpy(raw.data() + block * 34, &d, 2);
  }
  ZERO_ASSIGN(packed, pack_q8_tiles(raw, s.k));
  Data d;
  d.weights.assign(reinterpret_cast<const uint8_t*>(packed.payload.data()),
                   reinterpret_cast<const uint8_t*>(packed.payload.data()) + packed.payload.size() * sizeof(packed.payload[0]));
  d.scales.assign(reinterpret_cast<const uint8_t*>(packed.scales.data()),
                  reinterpret_cast<const uint8_t*>(packed.scales.data()) + packed.scales.size() * sizeof(packed.scales[0]));
  const uint32_t m = 8;
  std::vector<float> x(size_t(s.k) * m);
  for (auto& v : x) v = float(int(rng() % 2001) - 1000) / 1000.f;
  std::vector<uint8_t> raw_x(x.size() * 4);
  std::memcpy(raw_x.data(), x.data(), raw_x.size());
  ZERO_ASSIGN(src, upload(ctx, raw_x));
  ZERO_ASSIGN(input, device(ctx, size_t(m) * s.k * 68 / 32));
  ZERO_ASSIGN(step, upload(ctx, std::vector<uint8_t>(64, 0)));
  const uint32_t header[4]{0, m, 0, 0};
  ZERO_CHECK(ctx.copy(step.mapped(), header, sizeof header));
  ZERO_ASSIGN(pack, Qwen4ZeKernel::load(ctx, dir, "q16_pack"));
  ZERO_ASSIGN(batch, ZeBatch::create(ctx, 1));
  ZERO_CHECK(ctx.fill_zero(input.mapped(), input.size()));
  ZERO_CHECK(batch.add("pack", pack.kernel, {qwen4_pack_groups(m, s.k), 1, 1}, {128, 1, 1},
                       {src, src, input, step, u(m), u(s.k), u(5)}));
  ZERO_CHECK(batch.prepare()); ZERO_CHECK(batch.run());
  d.words.resize(input.size());
  ZERO_CHECK(ctx.copy(d.words.data(), input.mapped(), input.size()));
  return d;
}

[[nodiscard]] Result<Qwen4ZeKernel> load(ZeContext& ctx, const char* dir) {
  ZERO_ASSIGN(kernel, Qwen4ZeKernel::load(ctx, dir, "q8_xmx_verify"));
  const auto& info = kernel.kernel.info();
  if (info.subgroup_size != 8 || info.spill_bytes || info.private_bytes)
    return failure("q8_xmx_verify must be SIMD8 without spills or private memory", ErrorCode::validation);
  return kernel;
}

// One buffer of a run: plain device memory or across the boundary, with its data `offset` bytes into the view.
struct Placed {
  std::unique_ptr<ZeBoundaryMemory> across;
  std::unique_ptr<ZeBuffer> plain;
  size_t offset = 0;
  const ZeBuffer& buffer() const { return across ? across->buffer() : *plain; }
  ZeArg arg() const { return ZeArg(buffer(), offset); }
};
[[nodiscard]] Result<Placed> place(ZeContext& ctx, const std::vector<uint8_t>& data, size_t offset, size_t below) {
  Placed p;
  p.offset = offset;
  std::vector<uint8_t> all(offset + data.size() + slack, 0);
  std::memcpy(all.data() + offset, data.data(), data.size());
  if (below) {
    ZERO_ASSIGN(made, ZeBoundaryMemory::create(ctx, all.size(), below));
    p.across = std::move(made);
  } else {
    ZERO_ASSIGN(made, device(ctx, all.size()));
    p.plain = std::make_unique<ZeBuffer>(std::move(made));
  }
  ZERO_CHECK(ctx.copy(p.buffer().mapped(), all.data(), all.size()));
  return p;
}

struct Where { size_t offset = 0, below = 0; };
[[nodiscard]] Result<std::vector<uint32_t>> once(ZeContext& ctx, const Qwen4ZeKernel& kernel, const Data& d, const Shape& s,
                                                 uint32_t live, Where words, Where weights, Where scales, Where y) {
  ZERO_ASSIGN(w, place(ctx, d.words, words.offset, words.below));
  ZERO_ASSIGN(a, place(ctx, d.weights, weights.offset, weights.below));
  ZERO_ASSIGN(sc, place(ctx, d.scales, scales.offset, scales.below));
  const size_t out = size_t(8) * s.n + guard_words;
  std::vector<uint8_t> fill(out * 4, 0xa5);
  ZERO_ASSIGN(o, place(ctx, fill, y.offset, y.below));
  ZERO_ASSIGN(step, upload(ctx, std::vector<uint8_t>(64, 0)));
  ZERO_ASSIGN(batch, ZeBatch::create(ctx, 1));
  ZERO_CHECK(batch.add("q8_xmx_verify", kernel.kernel, {(s.n + 31) / 32, 1, 1}, {32, 1, 1},
                       {w.arg(), a.arg(), sc.arg(), o.arg(), step, u(live), u(s.k), u(s.n)}));
  ZERO_CHECK(batch.prepare()); ZERO_CHECK(batch.run());
  // The whole view, so that writes before the data or past it show too.
  std::vector<uint32_t> got(o.buffer().size() / 4);
  ZERO_CHECK(ctx.copy(got.data(), o.buffer().mapped(), got.size() * 4));
  for (size_t i = 0; i < y.offset / 4; ++i)
    if (got[i] != 0) return failure("write before y");
  return std::vector<uint32_t>(got.begin() + std::ptrdiff_t(y.offset / 4), got.begin() + std::ptrdiff_t(y.offset / 4 + out));
}

[[nodiscard]] Status sane(const std::vector<uint32_t>& want, const Shape& s, uint32_t live) {
  size_t written = 0;
  for (size_t i = 0; i < size_t(live) * s.n; ++i) written += want[i] != guard;
  if (written != size_t(live) * s.n) return failure("baseline left live rows unwritten");
  for (size_t i = size_t(live) * s.n; i < want.size(); ++i)
    if (want[i] != guard) return failure("baseline wrote past the live rows");
  return {};
}

[[nodiscard]] Result<std::vector<Shape>> shapes(std::string_view list) {
  std::vector<Shape> out;
  for (size_t at = 0; at < list.size();) {
    const size_t end = std::min(list.find(',', at), list.size()), x = list.find('x', at);
    if (x >= end) return failure("shapes: KxN");
    ZERO_ASSIGN(k, parse_number<uint32_t>(list.substr(at, x - at), "k"));
    ZERO_ASSIGN(n, parse_number<uint32_t>(list.substr(x + 1, end - x - 1), "n"));
    out.push_back({k, n});
    at = end + 1;
  }
  return out;
}

[[nodiscard]] Status bits(ZeContext& ctx, int argc, char** argv) {
  ZERO_ASSIGN(list, shapes(argv[2]));
  const std::string_view lives = argv[3];
  std::vector<Qwen4ZeKernel> kernels;
  for (int i = 4; i < argc; ++i) { ZERO_ASSIGN(k, load(ctx, argv[i])); kernels.push_back(std::move(k)); }
  for (const auto& s : list) {
    ZERO_ASSIGN(d, make(ctx, argv[4], s, 1));
    std::vector<size_t> wrong(kernels.size(), 0);
    size_t compared = 0;
    for (char c : lives) {
      const uint32_t live = uint32_t(c - '0');
      ZERO_ASSIGN(want, once(ctx, kernels[0], d, s, live, {}, {}, {}, {}));
      ZERO_CHECK(sane(want, s, live));
      for (size_t a = 1; a < kernels.size(); ++a) {
        ZERO_ASSIGN(got, once(ctx, kernels[a], d, s, live, {}, {}, {}, {}));
        if (got != want) ++wrong[a];
        // Views: the activations at 8 bytes (d64 blocks), the others at a dword.
        ZERO_ASSIGN(moved, once(ctx, kernels[a], d, s, live, {8, 0}, {4, 0}, {4, 0}, {4, 0}));
        if (moved != want) ++wrong[a];
      }
      ++compared;
    }
    for (size_t a = 1; a < kernels.size(); ++a)
      std::cout << std::format("{}x{} {}: {} live counts, plain and views, {} differ\n", s.k, s.n, argv[4 + a], compared,
                               wrong[a]);
  }
  return {};
}

[[nodiscard]] Status cross(ZeContext& ctx, int argc, char** argv) {
  ZERO_ASSIGN(list, shapes(argv[2]));
  ZERO_ASSIGN(live, parse_number<uint32_t>(argv[3], "live"));
  std::vector<Qwen4ZeKernel> kernels;
  for (int i = 4; i < argc; ++i) { ZERO_ASSIGN(k, load(ctx, argv[i])); kernels.push_back(std::move(k)); }
  for (const auto& s : list) {
    ZERO_ASSIGN(d, make(ctx, argv[4], s, 1));
    ZERO_ASSIGN(want, once(ctx, kernels[0], d, s, live, {}, {}, {}, {}));
    ZERO_CHECK(sane(want, s, live));
    const size_t y_bytes = (size_t(8) * s.n + guard_words) * 4;
    struct Which { const char* name; int buffer; size_t bytes; std::vector<size_t> offsets; };
    // words first: a lost or stale carry there stays in the mapped copies.
    const std::vector<Which> all{{"words", 0, d.words.size(), {0, 8, 24}}, {"weights", 1, d.weights.size(), {0, 4, 32, 64, 96}},
                                 {"scales", 2, d.scales.size(), {0, 4, 12}}, {"y", 3, y_bytes, {0, 4}}};
    for (const auto& which : all) {
      std::vector<size_t> splits;
      const size_t size = which.bytes;
      for (size_t at = 256; at < size && splits.size() < 80; at += 256) splits.push_back(at);
      for (size_t at = size / 2 / 256 * 256; at < size && splits.size() < 110; at += 256 * 13) if (at) splits.push_back(at);
      for (size_t a = 1; a < kernels.size(); ++a) {
        size_t runs = 0, wrong = 0, first_off = 0, first_below = 0;
        for (const size_t offset : which.offsets)
          for (const size_t below : splits) {
            Where w[4];
            w[which.buffer] = {offset, below};
            ZERO_ASSIGN(got, once(ctx, kernels[a], d, s, live, w[0], w[1], w[2], w[3]));
            ++runs;
            if (got != want) { if (!wrong) { first_off = offset; first_below = below; } ++wrong; }
            if (wrong) break;
          }
        std::cout << std::format("{}x{} {} across in {}: {} runs, {} wrong", s.k, s.n, which.name, argv[4 + a], runs, wrong);
        if (wrong) std::cout << std::format(" (first: offset {} below {})", first_off, first_below);
        std::cout << std::endl;
        if (wrong) return failure("stopping at the first wrong result");
      }
    }
  }
  return {};
}

[[nodiscard]] Status timing(ZeContext& ctx, int argc, char** argv) {
  const std::string mode = argv[2];
  ZERO_ASSIGN(list, shapes(argv[3]));
  ZERO_ASSIGN(rounds, parse_number<uint32_t>(argv[4], "rounds"));
  constexpr uint32_t layers = 48, live = 5;
  std::vector<std::string> dirs(argv + 5, argv + argc);
  for (const auto& s : list) {
    // seq: four equal dispatches a submission, one time each. lead: q16_pack, then one dispatch. nofill: alone
    // without the fill between submissions.
    const bool single = mode == "alone" || mode == "gap" || mode == "seq" || mode == "lead" || mode == "nofill";
    const uint32_t matrices = single ? 1u : layers;
    ZERO_ASSIGN(d, make(ctx, dirs[0].c_str(), s, matrices));
    const size_t weight_stride = d.weights.size() / matrices, scale_stride = d.scales.size() / matrices;
    ZERO_ASSIGN(words, upload(ctx, d.words));
    ZERO_ASSIGN(weights, upload(ctx, d.weights));
    ZERO_ASSIGN(scales, upload(ctx, d.scales));
    ZERO_ASSIGN(step, upload(ctx, std::vector<uint8_t>(64, 0)));
    const uint32_t header[4]{0, 8, 0, 0};
    ZERO_CHECK(ctx.copy(step.mapped(), header, sizeof header));
    ZERO_ASSIGN(output, device(ctx, size_t(8) * s.n * 4));
    ZERO_ASSIGN(output2, device(ctx, size_t(8) * s.n * 4));
    ZERO_ASSIGN(output3, device(ctx, size_t(8) * s.n * 4));
    // The neighbour of a mixed recording: another kernel between the projections, as in the model.
    ZERO_ASSIGN(pack, Qwen4ZeKernel::load(ctx, dirs[0].c_str(), "q16_pack"));
    ZERO_ASSIGN(src, upload(ctx, std::vector<uint8_t>(size_t(s.k) * 8 * 4, 0)));
    ZERO_ASSIGN(scratch, device(ctx, size_t(8) * s.k * 68 / 32));
    struct Arm { Qwen4ZeKernel kernel; std::unique_ptr<ZeBatch> batch; std::vector<double> us, total;
                 std::vector<double> at[4] = {}; };
    // cold: before every third dispatch, COPIES separately loaded modules run once each on a 256 x 8 matrix, so that
    // the code of the measured kernel is no longer near the threads, as after the model's other kernels. Then three
    // dispatches in a row, as q, k and v: times by place.
    const char* wanted = std::getenv("COPIES");
    uint32_t copies = 0;
    // both: cold, with the 17 MB projection before the other modules.
    const bool cold = mode == "cold" || mode == "both";
    if (cold) { ZERO_ASSIGN(c, parse_number<uint32_t>(wanted ? wanted : "32", "COPIES")); copies = c; }
    std::vector<Qwen4ZeKernel> noise;
    for (uint32_t i = 0; i < copies; ++i) {
      ZERO_ASSIGN(k, Qwen4ZeKernel::load(ctx, dirs[0].c_str(), "q8_xmx_verify"));
      noise.push_back(std::move(k));
    }
    ZERO_ASSIGN(small_words, device(ctx, 17 * 256));
    ZERO_ASSIGN(small_weights, device(ctx, 256 * 8));
    ZERO_ASSIGN(small_scales, device(ctx, 256 * 8 / 16));
    ZERO_ASSIGN(small_y, device(ctx, 8 * 8 * 4));
    ZERO_CHECK(ctx.fill_zero(small_words.mapped(), small_words.size()));
    ZERO_CHECK(ctx.fill_zero(small_weights.mapped(), small_weights.size()));
    ZERO_CHECK(ctx.fill_zero(small_scales.mapped(), small_scales.size()));
    // evict: a 17 MB projection by another kernel before each dispatch, as the model's other work pushes code and
    // data out of the caches.
    ZERO_ASSIGN(other, Qwen4ZeKernel::load(ctx, dirs[0].c_str(), "q8_xmx_a16"));
    ZERO_ASSIGN(big_words, device(ctx, size_t(32) * 2048 * 68 / 32));
    ZERO_ASSIGN(big_weights, device(ctx, size_t(2048) * 8192 * 4));
    ZERO_ASSIGN(big_scales, device(ctx, size_t(2048) * 8192 / 16 * 4));
    ZERO_ASSIGN(big_y, device(ctx, size_t(32) * 8192 * 4));
    ZERO_CHECK(ctx.fill_zero(big_words.mapped(), big_words.size()));
    ZERO_CHECK(ctx.fill_zero(big_weights.mapped(), big_weights.size()));
    ZERO_CHECK(ctx.fill_zero(big_scales.mapped(), big_scales.size()));
    std::vector<Arm> arms;
    for (const auto& dir : dirs) {
      ZERO_ASSIGN(kernel, load(ctx, dir.c_str()));
      ZERO_ASSIGN(batch, ZeBatch::create(ctx, layers * (4 + copies)));
      const uint32_t count = mode == "seq" ? 4u : single ? 1u : cold ? 24u : layers;
      const std::array<uint32_t, 3> grid{(s.n + 31) / 32, 1, 1}, group{32, 1, 1};
      for (uint32_t i = 0; i < count; ++i) {
        const ZeArg a(weights, (i % matrices) * weight_stride), c(scales, (i % matrices) * scale_stride);
        if (mode == "mixed" || mode == "trio" || mode == "lead")
          ZERO_CHECK(batch.add("q16_pack", pack.kernel, {qwen4_pack_groups(8, s.k), 1, 1}, {128, 1, 1},
                               {src, src, scratch, step, u(8), u(s.k), u(5)}));
        if (mode == "evict" || mode == "both")
          ZERO_CHECK(batch.add("q8_xmx_a16", other.kernel, {1, 16, 1}, {128, 1, 1},
                               {big_words, ZeArg(big_weights, (i % 4) * size_t(2048) * 8192),
                                ZeArg(big_scales, (i % 4) * size_t(2048) * 8192 / 16), big_y, step, u(8), u(2048), u(8192)}));
        if (mode == "trio") {
          // wq, wk, wv: two projections without a barrier, then a third that closes them.
          ZERO_CHECK(batch.add("q8_xmx_verify", kernel.kernel, grid, group,
                               {words, a, c, output2, step, u(live), u(s.k), u(s.n)}, false));
          ZERO_CHECK(batch.add("q8_xmx_verify", kernel.kernel, grid, group,
                               {words, a, c, output3, step, u(live), u(s.k), u(s.n)}, false));
        }
        if (cold)
          for (auto& k : noise)
            ZERO_CHECK(batch.add("noise", k.kernel, {1, 1, 1}, group,
                                 {small_words, small_weights, small_scales, small_y, step, u(live), u(256), u(8)}));
        ZERO_CHECK(batch.add("q8_xmx_verify", kernel.kernel, grid, group,
                             {words, a, c, output, step, u(live), u(s.k), u(s.n)}));
        if (cold)
          for (int more = 0; more < 2; ++more)
            ZERO_CHECK(batch.add("q8_xmx_verify", kernel.kernel, grid, group,
                                 {words, ZeArg(weights, (i + 24) * weight_stride), ZeArg(scales, (i + 24) * scale_stride),
                                  output, step, u(live), u(s.k), u(s.n)}));
      }
      ZERO_CHECK(batch.prepare());
      arms.push_back({std::move(kernel), std::make_unique<ZeBatch>(std::move(batch)), {}, {}});
    }
    constexpr uint32_t warm = 3;
    for (uint32_t r = 0; r < rounds + warm; ++r)
      for (size_t j = 0; j < arms.size(); ++j) {
        const size_t a = (j + r) % arms.size();
        if (single && mode != "nofill") ZERO_CHECK(ctx.fill_zero(output.mapped(), output.size()));
        if (mode == "gap") std::this_thread::sleep_for(std::chrono::milliseconds(3));
        ZERO_CHECK(arms[a].batch->run(true));
        ZERO_ASSIGN(times, arms[a].batch->timings());
        if (r < warm) continue;
        for (size_t i = 0; i < times.dispatch_ms.size(); ++i)
          if (arms[a].batch->name(i) == "q8_xmx_verify") {
            arms[a].us.push_back(times.dispatch_ms[i] * 1000);
            if (mode == "seq") { arms[a].at[i % 4].push_back(times.dispatch_ms[i] * 1000); }
            if (cold) {
              const size_t place = i % (copies + 3 + (mode == "both" ? 1 : 0)) - copies - (mode == "both" ? 1 : 0);
              arms[a].at[place].push_back(times.dispatch_ms[i] * 1000);
            }
          }
        arms[a].total.push_back(times.total_ms * 1000);
      }
    const auto median = [](std::vector<double> v) { std::sort(v.begin(), v.end()); return v[v.size() / 2]; };
    for (size_t a = 0; a < arms.size(); ++a) {
      std::string name = dirs[a];
      if (const auto p = name.rfind('/'); p != std::string::npos) name = name.substr(p + 1);
      std::cout << std::format("{:5} {:4}x{:<5} {:24} dispatch {:8.2f} us  list {:10.1f} us", mode, s.k, s.n, name,
                               median(arms[a].us), median(arms[a].total));
      if (a) std::cout << std::format("  speed {:.3f}x (list {:.3f}x)", median(arms[0].us) / median(arms[a].us),
                                      median(arms[0].total) / median(arms[a].total));
      if (mode == "seq" || cold) {
        std::cout << "  by index:";
        for (auto& col : arms[a].at) if (!col.empty()) std::cout << std::format(" {:.2f}", median(col));
      }
      std::cout << "\n";
    }
  }
  return {};
}

[[nodiscard]] Status run(int argc, char** argv) {
  if (argc < 5) return failure("usage: see the top of rv.cpp");
  ZERO_ASSIGN(ctx, ZeContext::create());
  const std::string verb = argv[1];
  if (verb == "bits") return bits(*ctx, argc, argv);
  if (verb == "cross") return cross(*ctx, argc, argv);
  if (verb == "time" && argc >= 6) return timing(*ctx, argc, argv);
  return failure("unknown verb");
}
} // namespace
int main(int argc, char** argv) {
  const auto status = run(argc, argv);
  if (!status) std::cerr << "rv: " << status.error().message << '\n';
  return status ? 0 : 1;
}

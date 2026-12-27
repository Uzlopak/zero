// check KxN[,..] LIVE BASE_DIR DIR... : the variants in DIR against BASE_DIR (the shipped q8_xmx_verify.bin and
// q16_pack.bin), each of the four buffers in turn across a 4 GiB boundary, at splits every 256 bytes and at several
// view offsets. A variant that moves 64-bit pointers on in place carries only where a lane's low word sits just under
// the boundary, which for the weights needs a view offset (`ze_studio --boundary` has none, and a copy with the
// +64 carry broken passed it). Also: the same bits at plain places, and with all four views moved at once.
// Taken from the reviewer's program. Build from the repository root, after the engine is built:
//   g++ -std=gnu++23 -fno-exceptions -O2 -Isrc studio/q8_xmx_verify/boundary-views/check.cpp -o build/q8_xmx_verify_views
//   followed by -Wl,--start-group build/libqwen4_ze.a build/libzero_ze.a build/libzero_core.a build/librapidyaml.a
//   build/libsimdjson.a -Wl,--end-group -lze_loader -lpthread
// Each DIR holds the variant's q8_xmx_verify.bin. A lost carry lands in a mapped copy 4 GiB lower
// (ZeBoundaryMemory), so a broken variant gives wrong words, no fault. K from 768 up, or the weight scales never
// cross a boundary on their jump to the next group of four steps.
#include "format/q8_codec.hpp"
#include "layers/dense.hpp"
#include "runner/kernel.hpp"
#include "ze/batch.hpp"
#include "ze/boundary.hpp"
#include <algorithm>
#include <cstring>
#include <format>
#include <iostream>
#include <memory>
#include <random>
#include <string>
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

// Random Q8_0 weights in the engine's tiles, and eight tokens of activations packed by q16_pack.
[[nodiscard]] Result<Data> make(ZeContext& ctx, const char* dir, const Shape& s) {
  std::mt19937 rng(7 + s.k * 3 + s.n);
  std::vector<uint8_t> raw(size_t(s.k) * s.n / 32 * 34);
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
struct Where { size_t offset = 0, below = 0; };
[[nodiscard]] Result<Placed> place(ZeContext& ctx, const std::vector<uint8_t>& data, const Where& where) {
  Placed p;
  p.offset = where.offset;
  std::vector<uint8_t> all(where.offset + data.size() + slack, 0);
  std::memcpy(all.data() + where.offset, data.data(), data.size());
  if (where.below) {
    ZERO_ASSIGN(made, ZeBoundaryMemory::create(ctx, all.size(), where.below));
    p.across = std::move(made);
  } else {
    ZERO_ASSIGN(made, device(ctx, all.size()));
    p.plain = std::make_unique<ZeBuffer>(std::move(made));
  }
  ZERO_CHECK(ctx.copy(p.buffer().mapped(), all.data(), all.size()));
  return p;
}

// y's rows and the guard after them; buffers in the order words, weights, scales, y.
[[nodiscard]] Result<std::vector<uint32_t>> once(ZeContext& ctx, const Qwen4ZeKernel& kernel, const Data& d, const Shape& s,
                                                 uint32_t live, const Where (&where)[4]) {
  ZERO_ASSIGN(w, place(ctx, d.words, where[0]));
  ZERO_ASSIGN(a, place(ctx, d.weights, where[1]));
  ZERO_ASSIGN(sc, place(ctx, d.scales, where[2]));
  const size_t out = size_t(8) * s.n + guard_words;
  ZERO_ASSIGN(o, place(ctx, std::vector<uint8_t>(out * 4, 0xa5), where[3]));
  ZERO_ASSIGN(step, upload(ctx, std::vector<uint8_t>(64, 0)));
  ZERO_ASSIGN(batch, ZeBatch::create(ctx, 1));
  ZERO_CHECK(batch.add("q8_xmx_verify", kernel.kernel, {(s.n + 31) / 32, 1, 1}, {32, 1, 1},
                       {w.arg(), a.arg(), sc.arg(), o.arg(), step, u(live), u(s.k), u(s.n)}));
  ZERO_CHECK(batch.prepare()); ZERO_CHECK(batch.run());
  // The whole view, so that writes before the data show too.
  std::vector<uint32_t> got(o.buffer().size() / 4);
  ZERO_CHECK(ctx.copy(got.data(), o.buffer().mapped(), got.size() * 4));
  for (size_t i = 0; i < where[3].offset / 4; ++i)
    if (got[i] != 0) return failure("write before y");
  const auto begin = got.begin() + std::ptrdiff_t(where[3].offset / 4);
  return std::vector<uint32_t>(begin, begin + std::ptrdiff_t(out));
}

[[nodiscard]] Status sane(const std::vector<uint32_t>& want, const Shape& s, uint32_t live) {
  for (size_t i = 0; i < want.size(); ++i)
    if ((want[i] != guard) != (i < size_t(live) * s.n)) return failure("baseline wrote other rows than the live ones");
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

[[nodiscard]] Status check(ZeContext& ctx, int argc, char** argv) {
  ZERO_ASSIGN(list, shapes(argv[1]));
  ZERO_ASSIGN(live, parse_number<uint32_t>(argv[2], "live"));
  std::vector<Qwen4ZeKernel> kernels;
  for (int i = 3; i < argc; ++i) { ZERO_ASSIGN(k, load(ctx, argv[i])); kernels.push_back(std::move(k)); }
  size_t failures = 0;
  for (const auto& s : list) {
    ZERO_ASSIGN(d, make(ctx, argv[3], s));
    const Where plain[4]{};
    // The activations move by 8 bytes (64-bit block loads), the others by a dword.
    const Where moved[4]{{8, 0}, {4, 0}, {4, 0}, {4, 0}};
    ZERO_ASSIGN(want, once(ctx, kernels[0], d, s, live, plain));
    ZERO_CHECK(sane(want, s, live));
    for (size_t a = 1; a < kernels.size(); ++a) {
      ZERO_ASSIGN(got, once(ctx, kernels[a], d, s, live, plain));
      ZERO_ASSIGN(shifted, once(ctx, kernels[a], d, s, live, moved));
      const bool wrong = got != want || shifted != want;
      failures += wrong;
      std::cout << std::format("{}x{} plain and views, {}: {}\n", s.k, s.n, argv[3 + a], wrong ? "DIFFER" : "same");
    }
    struct Which { const char* name; int buffer; size_t bytes; std::vector<size_t> offsets; };
    const std::vector<Which> all{{"words", 0, d.words.size(), {0, 8, 24}}, {"weights", 1, d.weights.size(), {0, 4, 32, 64, 96}},
                                 {"scales", 2, d.scales.size(), {0, 4, 8, 12}},
                                 {"y", 3, (size_t(8) * s.n + guard_words) * 4, {0, 4}}};
    for (const auto& which : all) {
      std::vector<size_t> splits;
      for (size_t at = 256; at < which.bytes && splits.size() < 80; at += 256) splits.push_back(at);
      for (size_t at = which.bytes / 2 / 256 * 256; at < which.bytes && splits.size() < 110; at += 256 * 13)
        if (at) splits.push_back(at);
      for (size_t a = 1; a < kernels.size(); ++a) {
        size_t runs = 0, wrong = 0, first_offset = 0, first_below = 0;
        for (const size_t offset : which.offsets)
          for (const size_t below : splits) {
            if (wrong) break;
            Where where[4]{};
            where[which.buffer] = {offset, below};
            ZERO_ASSIGN(got, once(ctx, kernels[a], d, s, live, where));
            ++runs;
            if (got != want) { wrong = 1; first_offset = offset; first_below = below; }
          }
        failures += wrong;
        std::cout << std::format("{}x{} {} across, {}: {} runs, ", s.k, s.n, which.name, argv[3 + a], runs);
        if (wrong) std::cout << std::format("WRONG at offset {} below {}\n", first_offset, first_below);
        else std::cout << "all same\n";
        std::cout.flush();
      }
    }
  }
  if (failures) return failure("some results differ", ErrorCode::validation);
  return {};
}

[[nodiscard]] Status run(int argc, char** argv) {
  if (argc < 5) return failure("usage: check KxN[,..] LIVE BASE_DIR DIR...");
  ZERO_ASSIGN(ctx, ZeContext::create());
  return check(*ctx, argc, argv);
}
} // namespace

int main(int argc, char** argv) {
  const auto status = run(argc, argv);
  if (!status) std::cerr << "check: " << status.error().message << '\n';
  return status ? 0 : 1;
}

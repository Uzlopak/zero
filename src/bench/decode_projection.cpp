#include "format/q8_codec.hpp"
#include "layers/dense.hpp"
#include "runner/kernel.hpp"
#include "ze/batch.hpp"
#include <algorithm>
#include <array>
#include <bit>
#include <cstring>
#include <format>
#include <iostream>
#include <random>
#include <string_view>
#include <vector>

namespace {
using namespace zero;
constexpr uint32_t layers = 8, m = 8;
constexpr size_t working_set = 64u << 20, guard_words = 32;
constexpr uint32_t guard = 0xa5a5a5a5u;

[[nodiscard]] Result<ZeBuffer> device(ZeContext& ctx, size_t bytes) {
  return ZeBuffer::create(ctx, bytes, ZeMemory::device_unfilled);
}
template<class T> [[nodiscard]] Result<ZeBuffer> upload(ZeContext& ctx, const std::vector<T>& data) {
  ZERO_ASSIGN(buffer, device(ctx, data.size() * sizeof(T)));
  ZERO_CHECK(ctx.copy(buffer.mapped(), data.data(), buffer.size()));
  return buffer;
}
struct Fixture {
  ZeBuffer words, scales, input, low, step;
  size_t word_stride, scale_stride;
  uint32_t sets;
};

[[nodiscard]] Result<Fixture> fixture(ZeContext& ctx, const char* dir, bool q8, uint32_t k, uint32_t n) {
  std::mt19937 rng(61 + k + n);
  const size_t blocks_per_matrix = size_t(k) * n / (q8 ? 32 : 256);
  const size_t raw_stride = blocks_per_matrix * (q8 ? 34 : 176);
  const uint32_t sets = uint32_t(std::max<size_t>(1, (working_set + layers * raw_stride - 1) / (layers * raw_stride)));
  std::vector<uint8_t> raw(size_t(sets) * layers * raw_stride);
  for (auto& b : raw) b = uint8_t(rng());
  for (size_t block = 0; block < raw.size() / (q8 ? 34 : 176); ++block) {
    auto* p = raw.data() + block * (q8 ? 34 : 176);
    const _Float16 d = _Float16((q8 ? 0.001f : 0.002f) * float(1 + rng() % 3));
    std::memcpy(p, &d, 2);
    if (!q8) {
      const _Float16 dmin = _Float16(0.003f * float(4 + rng() % 3));
      std::memcpy(p + 2, &dmin, 2);
    }
  }
  ZeBuffer words, scales;
  size_t word_stride, scale_stride = 0;
  if (q8) {
    ZERO_ASSIGN(packed, pack_q8_tiles(raw, k));
    ZERO_ASSIGN(w, upload(ctx, packed.payload));
    ZERO_ASSIGN(s, upload(ctx, packed.scales));
    words = std::move(w); scales = std::move(s);
    word_stride = blocks_per_matrix * 32;
    scale_stride = blocks_per_matrix * 2;
  } else {
    ZERO_ASSIGN(w, upload(ctx, raw));
    words = std::move(w);
    word_stride = raw_stride;
  }
  std::vector<float> x(k);
  for (auto& value : x) value = float(int(rng() % 2001) - 1000) / 1000.f;
  ZERO_ASSIGN(src, upload(ctx, x));
  ZERO_ASSIGN(input, device(ctx, size_t(m) * k * (q8 ? 68 : 64) / 32));
  ZeBuffer low, step;
  ZERO_ASSIGN(pack, Qwen4ZeKernel::load(ctx, dir, q8 ? "q16_pack" : "f16_pack_tiled"));
  ZERO_ASSIGN(batch, ZeBatch::create(ctx, 1));
  const auto u = ZeArg::u32;
  if (q8) {
    ZERO_ASSIGN(s, upload(ctx, std::vector<uint32_t>{0, 1, 0, 0}));
    step = std::move(s);
    ZERO_CHECK(ctx.fill_zero(input.mapped(), input.size()));
    ZERO_CHECK(batch.add("pack", pack.kernel, {qwen4_pack_groups(1, k), 1, 1}, {128, 1, 1},
                         {src, src, input, step, u(m), u(k), u(5)}));
  } else {
    ZERO_ASSIGN(l, device(ctx, size_t(m) * k * 2));
    low = std::move(l);
    ZERO_CHECK(batch.add("pack", pack.kernel, {qwen4_pack_groups(1, k), 1, 1}, {128, 1, 1},
                         {src, input, low, u(m), u(k)}));
  }
  ZERO_CHECK(batch.prepare()); ZERO_CHECK(batch.run());
  return Fixture{std::move(words), std::move(scales), std::move(input), std::move(low), std::move(step),
                 word_stride, scale_stride, sets};
}
struct Arm { Qwen4ZeKernel kernel; ZeBuffer output; std::vector<ZeBatch> batches; };
[[nodiscard]] Result<Arm> make_arm(ZeContext& ctx, const char* dir, const Fixture& f, bool q8,
                                   uint32_t k, uint32_t n) {
  ZERO_ASSIGN(kernel, Qwen4ZeKernel::load(ctx, dir, q8 ? "q8_xmx_row" : "dense_q5k_row"));
  const auto& info = kernel.kernel.info();
  std::cerr << std::format("{} {} {}x{} subgroup={} registers={} slm={} spill={} private={}\n", dir,
                           q8 ? "q8" : "q5", k, n, info.subgroup_size, info.registers, info.local_bytes,
                           info.spill_bytes, info.private_bytes);
  if (info.subgroup_size != 8 || info.spill_bytes || info.private_bytes)
    return failure("projection requires SIMD8 without spills or private memory", ErrorCode::validation);
  ZERO_ASSIGN(output, device(ctx, (size_t(layers) * n + guard_words) * 4));
  std::vector<ZeBatch> batches;
  batches.reserve(f.sets);
  for (uint32_t set = 0; set < f.sets; ++set) {
    ZERO_ASSIGN(batch, ZeBatch::create(ctx, layers));
    for (uint32_t i = 0; i < layers; ++i) {
      const size_t index = size_t(set) * layers + i;
      if (q8)
        ZERO_CHECK(batch.add("q8_xmx_row", kernel.kernel, {(n + 3) / 4, 1, 1}, {32, 1, 1},
                             {f.input, ZeArg(f.words, index * f.word_stride), ZeArg(f.scales, index * f.scale_stride),
                              ZeArg(output, size_t(i) * n * 4), f.step, ZeArg::u32(m), ZeArg::u32(k), ZeArg::u32(n)}));
      else
        ZERO_CHECK(batch.add("dense_q5k_row", kernel.kernel, {n / 32, 1, 1}, {32, 1, 1},
                             {f.input, f.low, ZeArg(f.words, index * f.word_stride),
                              ZeArg(output, size_t(i) * n * 4)}));
    }
    ZERO_CHECK(batch.prepare());
    batches.push_back(std::move(batch));
  }
  return Arm{std::move(kernel), std::move(output), std::move(batches)};
}

[[nodiscard]] Status check(ZeContext& ctx, Arm& a, Arm& b, uint32_t n, uint32_t set) {
  const size_t count = size_t(layers) * n;
  std::vector<uint32_t> x(count + guard_words), y(x.size());
  for (unsigned side = 0; side < 2; ++side) {
    auto& arm = side ? b : a;
    auto& result = side ? y : x;
    std::fill_n(result.data(), count, side ? 0x7fc00002u : 0x7fc00001u);
    std::fill_n(result.data() + count, guard_words, guard);
    ZERO_CHECK(ctx.copy(arm.output.mapped(), result.data(), arm.output.size()));
    ZERO_CHECK(arm.batches[set].run());
    ZERO_CHECK(ctx.copy(result.data(), arm.output.mapped(), arm.output.size()));
    if (!std::all_of(result.data() + count, result.data() + count + guard_words,
                     [](uint32_t v) { return v == guard; }))
      return failure("output guard overwritten", ErrorCode::validation);
  }
  bool nonzero = false;
  for (size_t i = 0; i < count; ++i) {
    if (x[i] != y[i] || (x[i] & 0x7f800000u) == 0x7f800000u)
      return failure(std::format("set={} output={} baseline={:08x} candidate={:08x}", set, i, x[i], y[i]),
                     ErrorCode::validation);
    nonzero |= (x[i] & 0x7fffffffu) != 0;
  }
  if (!nonzero) return failure("projection output is all zero", ErrorCode::validation);
  return {};
}

[[nodiscard]] Status shape(ZeContext& ctx, char** argv, bool q8, uint32_t k, uint32_t n) {
  ZERO_ASSIGN(f, fixture(ctx, argv[1], q8, k, n));
  ZERO_ASSIGN(a, make_arm(ctx, argv[1], f, q8, k, n));
  ZERO_ASSIGN(b, make_arm(ctx, argv[2], f, q8, k, n));
  const size_t shared = f.words.size() + f.scales.size() + f.input.size() + f.low.size() + f.step.size();
  std::cerr << std::format("shape={}x{} rotating_sets={} shared_device_payload={} baseline_output={} "
                           "candidate_output={} total_device_payload={} bytes\n", k, n, f.sets, shared,
                           a.output.size(), b.output.size(), shared + a.output.size() + b.output.size());
  for (uint32_t s = 0; s < f.sets; ++s) ZERO_CHECK(check(ctx, a, b, n, s));
  std::array<Arm*, 2> arms{&a, &b};
  for (uint32_t rep = 0; rep < 24; ++rep) for (uint32_t order = 0; order < 2; ++order) {
    const uint32_t side = rep % 2 ? 1 - order : order, set = rep % f.sets;
    ZERO_CHECK(arms[side]->batches[set].run(true));
    ZERO_ASSIGN(times, arms[side]->batches[set].timings());
    if (times.dispatch_ms.size() != layers) return failure("unexpected timing count", ErrorCode::validation);
    for (uint32_t layer = 0; layer < layers; ++layer)
      std::cout << std::format("{},{},{},{},{},{},{},{},{},{:.6f}\n", q8 ? "q8" : "q5", k, n,
                               rep < 4 ? "warmup" : "sample", rep, order, side ? "candidate" : "baseline",
                               set, layer, times.dispatch_ms[layer] * 1000);
  }
  return check(ctx, a, b, n, 23 % f.sets);
}
[[nodiscard]] Status run(int argc, char** argv) {
  if (argc != 4) return failure("usage: decode_projection_bench BASE_KERNEL_DIR CANDIDATE_KERNEL_DIR q8|q5");
  const std::string_view mode = argv[3];
  if (mode != "q8" && mode != "q5") return failure("expected q8 or q5");
  ZERO_ASSIGN(ctx, ZeContext::create());
  std::cerr << "SLM is per workgroup; registers and private bytes are per thread. Device payload excludes "
               "runtime, modules and host allocations. GPU-event samples are screening, not model throughput.\n";
  std::cout << "mode,k,n,phase,rep,order,arm,set,layer,gpu_us\n";
  if (mode == "q5") return shape(*ctx, argv, false, 2048, 12288);
  for (const auto [k, n] : std::array<std::array<uint32_t, 2>, 4>{{{2048, 512}, {512, 2048},
                                                                  {4096, 2048}, {2048, 8192}}})
    ZERO_CHECK(shape(*ctx, argv, true, k, n));
  return {};
}
} // namespace
int main(int argc, char** argv) {
  const auto status = run(argc, argv);
  if (!status) std::cerr << "decode_projection_bench: " << status.error().message << '\n';
  return status ? 0 : 1;
}

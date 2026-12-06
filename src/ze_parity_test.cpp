// Level Zero kernels against the Vulkan kernels they replace: the same inputs must give the
// same bits. Scaffolding for the port; it goes once the Vulkan path does. argv[1] is the
// directory of assembled Level Zero modules.
#include "non_moe_gpu.hpp"
#include "vk_device.hpp"
#include "ze_batch.hpp"
#include "test_support.hpp"
#include <bit>
#include <limits>
#include <cstring>
#include <random>
#include <string>
#include <vector>

namespace {
using namespace zero;
// Graphs are wider than the live token count; padding rows must stay untouched.
constexpr uint32_t kLive = 3, kWidth = 5;
struct Step { uint32_t position = 0, count = kLive; float epsilon = 1e-6f, rope_base = 1e7f; };

std::vector<float> noise(size_t count, uint32_t seed, float scale = 1.f) {
  std::mt19937 rng(seed);
  std::uniform_real_distribution<float> uniform(-scale, scale);
  std::vector<float> values(count);
  for (float& value : values) value = uniform(rng);
  return values;
}

struct Both {
  VkDeviceContext& vk;
  ZeContext& ze;
  std::string modules;
  ZeModule module(const char* name) const { return test_value(ZeModule::load(ze, modules + "/" + name + ".bin")); }
};

struct Pair {  // the same floats in a Vulkan and a Level Zero buffer
  Buffer vk;
  ZeBuffer ze;
  Pair(const Both& both, const std::vector<float>& values)
      : vk(test_value(kernel_upload(both.vk, std::span<const float>(values)))),
        ze(test_value(ZeBuffer::create(both.ze, values.size() * 4))) {
    std::memcpy(ze.mapped(), values.data(), values.size() * 4);
  }
};

void same_bits(const Pair& pair, size_t count, const char* what) {
  test_require(std::memcmp(pair.vk.mapped(), pair.ze.mapped(), count * 4) == 0,
               std::string(what) + ": Level Zero differs from Vulkan");
}

// y = SiLU(gate) * up over the live tokens; padding rows stay zero.
void swiglu(const Both& both, const Buffer& vk_step, const ZeBuffer& ze_step) {
  constexpr uint32_t n = 384;
  Pair gate(both, noise(kWidth * n, 14, 4.f)), up(both, noise(kWidth * n, 15)), y(both, std::vector<float>(kWidth * n, 0.f));
  auto vulkan = test_value(KernelBatch::create(both.vk, 1));
  test_ok(vulkan.add("swiglu", "qwen35_swiglu", {kWidth, 1, n, 1, 1}, {2, 1, 1},
                     {{0, gate.vk}, {1, up.vk}, {3, y.vk, true}, {10, vk_step}}));
  test_ok(vulkan.prepare()); test_ok(vulkan.run());

  auto module = both.module("swiglu");
  auto kernel = test_value(module.kernel("swiglu"));
  auto level_zero = test_value(ZeBatch::create(both.ze, 1));
  test_ok(level_zero.add("swiglu", kernel, {(kWidth * n + 127) / 128, 1, 1}, {128, 1, 1},
                         {gate.ze, up.ze, y.ze, ze_step, ZeArg::u32(n)}));
  test_ok(level_zero.prepare()); test_ok(level_zero.run());
  same_bits(y, kWidth * n, "swiglu");
  // Not vacuous: live rows were written (and differ from the input), padding rows stayed zero.
  bool written = true, untouched = true;
  for (uint32_t i = 0; i < kLive * n; ++i) written = written && y.ze.data<float>()[i] != 0.f;
  for (uint32_t i = kLive * n; i < kWidth * n; ++i) untouched = untouched && y.ze.data<float>()[i] == 0.f;
  test_require(written && untouched, "swiglu left live rows empty or wrote into padding rows");
  test_require(kernel.info().spill_bytes == 0, "swiglu spills");
}

// y = RMSNorm(h (+ delta)) * w per token; FLAGS bit 0 adds delta into h, bit 2 takes the last live row.
void norm(const Both& both, const Buffer& vk_step, const ZeBuffer& ze_step) {
  constexpr uint32_t width = 1024;
  auto module = both.module("norm");
  auto kernel = test_value(module.kernel("norm"));
  test_require(kernel.info().spill_bytes == 0, "norm spills");
  for (uint32_t seed = 0; seed < 8; ++seed) for (uint32_t flags : {0u, 1u, 5u}) {
    const auto h0 = noise(kWidth * width, 70 + flags + 10 * seed, 3.f);
    Pair h_vk(both, h0), h_ze(both, h0), delta(both, noise(kWidth * width, 71)), w(both, noise(width, 72)),
        y(both, std::vector<float>(kWidth * width, 0.f));
    auto vulkan = test_value(KernelBatch::create(both.vk, 1));
    test_ok(vulkan.add("norm", "qwen35_norm", {kWidth, width, 1, 1, flags}, {kWidth, 1, 1},
                       {{0, delta.vk}, {1, w.vk}, {3, y.vk, true}, {4, h_vk.vk, true}, {10, vk_step}}));
    test_ok(vulkan.prepare()); test_ok(vulkan.run());
    auto level_zero = test_value(ZeBatch::create(both.ze, 1));
    test_ok(level_zero.add("norm", kernel, {kWidth, 1, 1}, {128, 1, 1},
                           {delta.ze, w.ze, y.ze, h_ze.ze, ze_step, ZeArg::u32(width), ZeArg::u32(flags)}));
    test_ok(level_zero.prepare()); test_ok(level_zero.run());
    test_require(std::memcmp(y.vk.mapped(), y.ze.mapped(), y.vk.size()) == 0, "norm: Level Zero output differs from Vulkan");
    test_require(std::memcmp(h_vk.vk.mapped(), h_ze.ze.mapped(), h_vk.vk.size()) == 0,
                 "norm: Level Zero residual stream differs from Vulkan");
    bool written = true, padding = true;
    for (uint32_t i = 0; i < kLive * width; ++i) written = written && y.ze.data<float>()[i] != 0.f;
    for (uint32_t i = kLive * width; i < kWidth * width; ++i) padding = padding && y.ze.data<float>()[i] == 0.f;
    test_require(written && padding, "norm left live rows empty or wrote into padding rows");
  }
}

// Depthwise causal conv + SiLU over N heads of 128 channels, history [channel][3]; the first EXTRA heads
// are L2 normalized. FLAGS bit 1 defers the history update to conv_commit (history must stay untouched).
void conv(const Both& both, const Buffer& vk_step, const ZeBuffer& ze_step) {
  constexpr uint32_t heads = 8, extra = 6, channels = heads * 128;
  auto module = both.module("conv");
  auto kernel = test_value(module.kernel("conv"));
  test_require(kernel.info().spill_bytes == 0, "conv spills");
  for (uint32_t seed = 0; seed < 8; ++seed) for (uint32_t flags : {1u, 3u}) {
    const auto history0 = noise(channels * 3, 80 + flags + 10 * seed);
    Pair x(both, noise(kWidth * channels, 81 + 10 * seed, 3.f)), taps(both, noise(channels * 4, 82)),
        y(both, std::vector<float>(kWidth * channels, 0.f)), h_vk(both, history0), h_ze(both, history0);
    auto vulkan = test_value(KernelBatch::create(both.vk, 1));
    test_ok(vulkan.add("conv", "qwen35_conv", {kWidth, 128, heads, extra, flags}, {heads, 1, 1},
                       {{0, x.vk}, {1, taps.vk}, {3, y.vk, true}, {4, h_vk.vk, true}, {10, vk_step}}));
    test_ok(vulkan.prepare()); test_ok(vulkan.run());
    auto level_zero = test_value(ZeBatch::create(both.ze, 1));
    test_ok(level_zero.add("conv", kernel, {heads, 1, 1}, {128, 1, 1},
                           {x.ze, taps.ze, y.ze, h_ze.ze, ze_step, ZeArg::u32(heads), ZeArg::u32(extra), ZeArg::u32(flags)}));
    test_ok(level_zero.prepare()); test_ok(level_zero.run());
    test_require(std::memcmp(y.vk.mapped(), y.ze.mapped(), y.vk.size()) == 0, "conv: Level Zero output differs from Vulkan");
    test_require(std::memcmp(h_vk.vk.mapped(), h_ze.ze.mapped(), h_vk.vk.size()) == 0, "conv: Level Zero history differs from Vulkan");
    const bool deferred = (flags & 2) != 0;
    test_require((std::memcmp(h_ze.ze.mapped(), history0.data(), history0.size() * 4) == 0) == deferred,
                 "conv: history must change exactly when the update is not deferred");
    bool written = true, padding = true;
    for (uint32_t i = 0; i < kLive * channels; ++i) written = written && y.ze.data<float>()[i] != 0.f;
    for (uint32_t i = kLive * channels; i < kWidth * channels; ++i) padding = padding && y.ze.data<float>()[i] == 0.f;
    test_require(written && padding, "conv left live rows empty or wrote into padding rows");
  }
}

// Applies the first `tokens` inputs of a deferred conv run to the history [channel][3].
void conv_commit(const Both& both, const Buffer& vk_step, const ZeBuffer& ze_step) {
  constexpr uint32_t heads = 8, channels = heads * 128;
  auto module = both.module("conv_commit");
  auto kernel = test_value(module.kernel("conv_commit"));
  test_require(kernel.info().spill_bytes == 0, "conv_commit spills");
  const auto history0 = noise(channels * 3, 90);
  Pair x(both, noise(kWidth * channels, 91)), h_vk(both, history0), h_ze(both, history0);
  auto vulkan = test_value(KernelBatch::create(both.vk, 1));
  test_ok(vulkan.add("commit", "qwen35_conv_commit", {kWidth, 128, heads, 1, 1}, {channels / 128, 1, 1},
                     {{0, x.vk}, {4, h_vk.vk, true}, {10, vk_step}}));
  test_ok(vulkan.prepare()); test_ok(vulkan.run());
  auto level_zero = test_value(ZeBatch::create(both.ze, 1));
  test_ok(level_zero.add("commit", kernel, {channels / 128, 1, 1}, {128, 1, 1}, {x.ze, h_ze.ze, ze_step, ZeArg::u32(channels)}));
  test_ok(level_zero.prepare()); test_ok(level_zero.run());
  test_require(std::memcmp(h_vk.vk.mapped(), h_ze.ze.mapped(), h_vk.vk.size()) == 0, "conv_commit: history differs from Vulkan");
  test_require(std::memcmp(h_ze.ze.mapped(), history0.data(), history0.size() * 4) != 0, "conv_commit left the history unchanged");
}

// Per head of 128: y = RMSNorm(o) * w * SiLU(z); grid (heads, tokens); tokens past step.tokens stay zero.
void gdn_out(const Both& both, const Buffer& vk_step, const ZeBuffer& ze_step) {
  constexpr uint32_t heads = 8, inner = heads * 128;
  auto module = both.module("gdn_out");
  auto kernel = test_value(module.kernel("gdn_out"));
  test_require(kernel.info().spill_bytes == 0, "gdn_out spills");
  for (uint32_t seed = 0; seed < 8; ++seed) {
    Pair x(both, noise(kWidth * inner, 100 + seed, 3.f)), w(both, noise(128, 101 + seed)), z(both, noise(kWidth * inner, 102 + seed, 3.f)),
        y(both, std::vector<float>(kWidth * inner, 0.f));
    auto vulkan = test_value(KernelBatch::create(both.vk, 1));
    test_ok(vulkan.add("out", "qwen35_gdn_out", {kWidth, 128, heads, 1, 1}, {heads, kWidth, 1},
                       {{0, x.vk}, {1, w.vk}, {2, z.vk}, {3, y.vk, true}, {10, vk_step}}));
    test_ok(vulkan.prepare()); test_ok(vulkan.run());
    auto level_zero = test_value(ZeBatch::create(both.ze, 1));
    test_ok(level_zero.add("out", kernel, {heads, kWidth, 1}, {128, 1, 1}, {x.ze, w.ze, z.ze, y.ze, ze_step, ZeArg::u32(heads)}));
    test_ok(level_zero.prepare()); test_ok(level_zero.run());
    test_require(std::memcmp(y.vk.mapped(), y.ze.mapped(), y.vk.size()) == 0, "gdn_out: Level Zero output differs from Vulkan");
    bool written = true, padding = true;
    for (uint32_t i = 0; i < kLive * inner; ++i) written = written && y.ze.data<float>()[i] != 0.f;
    for (uint32_t i = kLive * inner; i < kWidth * inner; ++i) padding = padding && y.ze.data<float>()[i] == 0.f;
    test_require(written && padding, "gdn_out left live rows empty or wrote into padding rows");
  }
}

// Joins attention key segments per (query head, token) and applies the output gate. Segment layout:
// WIDTH values, then the peak and the sum. An empty segment has a -inf peak and zero sums.
void attn_merge(const Both& both, const Buffer& vk_step, const ZeBuffer& ze_step) {
  constexpr uint32_t d = 256, heads = 4, segments = 3, stride = d + 2;
  auto module = both.module("attn_merge");
  auto kernel = test_value(module.kernel("attn_merge"));
  test_require(kernel.info().spill_bytes == 0, "attn_merge spills");
  for (uint32_t seed = 0; seed < 6; ++seed) {
    auto parts = noise(kWidth * heads * segments * stride, 110 + seed, 2.f);
    const auto peaks = noise(kWidth * heads * segments, 111 + seed, 3.f), sums = noise(kWidth * heads * segments, 112 + seed);
    for (uint32_t q = 0; q < kWidth * heads; ++q) {
      for (uint32_t s = 0; s < segments; ++s) {
        const uint32_t at = (q * segments + s) * stride;
        const bool empty = (q + s + seed) % 5 == 0 && s != 0;  // segment 0 stays populated: a query is never empty
        parts[at + d] = empty ? -std::numeric_limits<float>::infinity() : peaks[q * segments + s];
        parts[at + d + 1] = empty ? 0.f : std::fabs(sums[q * segments + s]) + 0.25f;
        if (empty) std::fill_n(parts.begin() + at, d, 0.f);
      }
    }
    Pair partials(both, parts), gate(both, noise(kWidth * heads * 2 * d, 113 + seed, 3.f)), y(both, std::vector<float>(kWidth * heads * d, 0.f));
    auto vulkan = test_value(KernelBatch::create(both.vk, 1));
    test_ok(vulkan.add("merge", "qwen35_attn_merge", {kWidth, d, heads, 1, segments}, {heads, kWidth, 1},
                       {{0, partials.vk}, {1, gate.vk}, {3, y.vk, true}, {10, vk_step}}));
    test_ok(vulkan.prepare()); test_ok(vulkan.run());
    auto level_zero = test_value(ZeBatch::create(both.ze, 1));
    test_ok(level_zero.add("merge", kernel, {heads, kWidth, 1}, {128, 1, 1},
                           {partials.ze, gate.ze, y.ze, ze_step, ZeArg::u32(heads), ZeArg::u32(d), ZeArg::u32(segments)}));
    test_ok(level_zero.prepare()); test_ok(level_zero.run());
    test_require(std::memcmp(y.vk.mapped(), y.ze.mapped(), y.vk.size()) == 0, "attn_merge: Level Zero output differs from Vulkan");
    bool written = true, padding = true;
    for (uint32_t i = 0; i < kLive * heads * d; ++i) written = written && y.ze.data<float>()[i] != 0.f;
    for (uint32_t i = kLive * heads * d; i < kWidth * heads * d; ++i) padding = padding && y.ze.data<float>()[i] == 0.f;
    test_require(written && padding, "attn_merge left live rows empty or wrote into padding rows");
  }
}

// RMSNorm + rotary over 256-wide heads: the first `heads` groups take queries from the interleaved [query][gate]
// projection, the next `kv` normalize keys into the cache [position][kv head][256] and append values.
void attn_prep(const Both& both) {
  constexpr uint32_t d = 256, heads = 4, kv = 2, rope = 64, first = 37;
  const Step at{first, kLive, 1e-6f, 1e7f};
  const Buffer vk_step = test_value(kernel_upload(both.vk, std::span<const Step>(&at, 1)));
  auto ze_step = test_value(ZeBuffer::create(both.ze, sizeof at));
  std::memcpy(ze_step.mapped(), &at, sizeof at);
  auto module = both.module("attn_prep");
  auto kernel = test_value(module.kernel("attn_prep"));
  test_require(kernel.info().spill_bytes == 0, "attn_prep spills");
  for (uint32_t seed = 0; seed < 6; ++seed) {
    const uint32_t positions = first + kWidth;
    Pair qg(both, noise(kWidth * heads * 2 * d, 120 + seed, 2.f)), qw(both, noise(d, 121 + seed)), kw(both, noise(d, 122 + seed)),
        k(both, noise(kWidth * kv * d, 123 + seed, 2.f)), v(both, noise(kWidth * kv * d, 124 + seed)),
        q(both, std::vector<float>(kWidth * heads * d, 0.f)), keys(both, std::vector<float>(size_t(positions) * kv * d, 0.f)),
        values(both, std::vector<float>(size_t(positions) * kv * d, 0.f));
    auto vulkan = test_value(KernelBatch::create(both.vk, 1));
    test_ok(vulkan.add("prep", "qwen35_attn_prep", {kWidth, d, heads, kv, rope}, {heads + kv, kWidth, 1},
                       {{0, qg.vk}, {1, qw.vk}, {2, kw.vk}, {3, q.vk, true}, {4, k.vk}, {5, v.vk}, {6, keys.vk, true},
                        {7, values.vk, true}, {10, vk_step}}));
    test_ok(vulkan.prepare()); test_ok(vulkan.run());
    auto level_zero = test_value(ZeBatch::create(both.ze, 1));
    test_ok(level_zero.add("prep", kernel, {heads + kv, kWidth, 1}, {128, 1, 1},
                           {qg.ze, qw.ze, kw.ze, q.ze, k.ze, v.ze, keys.ze, values.ze, ze_step, ZeArg::u32(heads), ZeArg::u32(kv),
                            ZeArg::u32(d), ZeArg::u32(rope)}));
    test_ok(level_zero.prepare()); test_ok(level_zero.run());
    test_require(std::memcmp(q.vk.mapped(), q.ze.mapped(), q.vk.size()) == 0, "attn_prep: queries differ from Vulkan");
    test_require(std::memcmp(keys.vk.mapped(), keys.ze.mapped(), keys.vk.size()) == 0, "attn_prep: key cache differs from Vulkan");
    test_require(std::memcmp(values.vk.mapped(), values.ze.mapped(), values.vk.size()) == 0, "attn_prep: value cache differs from Vulkan");
    bool written = true, padding = true;
    for (uint32_t i = 0; i < kLive * heads * d; ++i) written = written && q.ze.data<float>()[i] != 0.f;
    for (uint32_t i = kLive * heads * d; i < kWidth * heads * d; ++i) padding = padding && q.ze.data<float>()[i] == 0.f;
    for (uint32_t i = 0; i < first * kv * d; ++i) padding = padding && keys.ze.data<float>()[i] == 0.f;  // rows before position
    test_require(written && padding, "attn_prep left live rows empty or wrote outside its rows");
  }
}

// Applies the first `tokens` updates of a deferred delta-rule run: state = state * decay + delta * k per head, 128 x 128 state.
void gdn_commit(const Both& both, const Buffer& vk_step, const ZeBuffer& ze_step) {
  constexpr uint32_t width = 128, key_heads = 2, value_heads = 4, channels = (2 * key_heads + value_heads) * width;
  auto module = both.module("gdn_commit");
  auto kernel = test_value(module.kernel("gdn_commit"));
  test_require(kernel.info().spill_bytes == 0, "gdn_commit spills");
  for (uint32_t seed = 0; seed < 4; ++seed) {
    const auto state0 = noise(value_heads * width * width, 130 + seed, .5f);
    auto rate = noise(value_heads, 131 + seed);
    for (float& v : rate) v = -std::fabs(v);
    Pair mixed(both, noise(kWidth * channels, 132 + seed)), dt(both, noise(value_heads, 133 + seed)), a(both, rate),
        alpha(both, noise(kWidth * value_heads, 134 + seed, 30.f)),  // large values take the softplus > 20 branch
        deltas(both, noise(kWidth * value_heads * width, 135 + seed)), s_vk(both, state0), s_ze(both, state0);
    auto vulkan = test_value(KernelBatch::create(both.vk, 1));
    test_ok(vulkan.add("commit", "qwen35_gdn_commit", {kWidth, width, value_heads, key_heads, 1}, {width / 8, value_heads, 1},
                       {{0, mixed.vk}, {1, dt.vk}, {2, a.vk}, {4, s_vk.vk, true}, {5, alpha.vk}, {7, deltas.vk}, {10, vk_step}}));
    test_ok(vulkan.prepare()); test_ok(vulkan.run());
    auto level_zero = test_value(ZeBatch::create(both.ze, 1));
    test_ok(level_zero.add("commit", kernel, {width / 8, value_heads, 1}, {128, 1, 1},
                           {mixed.ze, dt.ze, a.ze, s_ze.ze, alpha.ze, deltas.ze, ze_step, ZeArg::u32(value_heads), ZeArg::u32(key_heads)}));
    test_ok(level_zero.prepare()); test_ok(level_zero.run());
    test_require(std::memcmp(s_vk.vk.mapped(), s_ze.ze.mapped(), s_vk.vk.size()) == 0, "gdn_commit: state differs from Vulkan");
    test_require(std::memcmp(s_ze.ze.mapped(), state0.data(), state0.size() * 4) != 0, "gdn_commit left the state unchanged");
  }
}

// Gated delta rule: state [value head][row][key column], one subgroup per row over all live tokens.
// FLAGS bit 1 defers the state write and records the deltas.
void gdn(const Both& both, const Buffer& vk_step, const ZeBuffer& ze_step) {
  constexpr uint32_t width = 128, key_heads = 2, value_heads = 4, channels = (2 * key_heads + value_heads) * width, inner = value_heads * width;
  auto module = both.module("gdn");
  auto kernel = test_value(module.kernel("gdn"));
  test_require(kernel.info().spill_bytes == 0, "gdn spills");
  for (uint32_t seed = 0; seed < 4; ++seed) for (uint32_t flags : {1u, 3u}) {
    const auto state0 = noise(value_heads * width * width, 140 + seed, .05f);
    auto rate = noise(value_heads, 141 + seed);
    for (float& v : rate) v = -std::fabs(v);
    Pair mixed(both, noise(kWidth * channels, 142 + seed)), dt(both, noise(value_heads, 143 + seed)), a(both, rate),
        alpha(both, noise(kWidth * value_heads, 144 + seed, 30.f)), beta(both, noise(kWidth * value_heads, 145 + seed, 3.f)),
        y(both, std::vector<float>(kWidth * inner, 0.f)), deltas(both, std::vector<float>(kWidth * inner, 0.f)),
        s_vk(both, state0), s_ze(both, state0);
    auto vulkan = test_value(KernelBatch::create(both.vk, 1));
    test_ok(vulkan.add("gdn", "qwen35_gdn", {kWidth, width, value_heads, key_heads, flags}, {width / 16, value_heads, 1},
                       {{0, mixed.vk}, {1, dt.vk}, {2, a.vk}, {3, y.vk, true}, {4, s_vk.vk, true}, {5, alpha.vk}, {6, beta.vk},
                        {7, deltas.vk, true}, {10, vk_step}}));
    test_ok(vulkan.prepare()); test_ok(vulkan.run());
    auto level_zero = test_value(ZeBatch::create(both.ze, 1));
    test_ok(level_zero.add("gdn", kernel, {width / 16, value_heads, 1}, {128, 1, 1},
                           {mixed.ze, dt.ze, a.ze, y.ze, s_ze.ze, alpha.ze, beta.ze, deltas.ze, ze_step, ZeArg::u32(value_heads),
                            ZeArg::u32(key_heads), ZeArg::u32(flags)}));
    test_ok(level_zero.prepare()); test_ok(level_zero.run());
    test_require(std::memcmp(y.vk.mapped(), y.ze.mapped(), y.vk.size()) == 0, "gdn: output differs from Vulkan");
    test_require(std::memcmp(deltas.vk.mapped(), deltas.ze.mapped(), deltas.vk.size()) == 0, "gdn: deltas differ from Vulkan");
    test_require(std::memcmp(s_vk.vk.mapped(), s_ze.ze.mapped(), s_vk.vk.size()) == 0, "gdn: state differs from Vulkan");
    const bool deferred = (flags & 2) != 0;
    test_require((std::memcmp(s_ze.ze.mapped(), state0.data(), state0.size() * 4) == 0) == deferred,
                 "gdn: state must change exactly when the update is not deferred");
    test_require(y.ze.data<float>()[0] != 0.f, "gdn wrote no output");
  }
}

// Int8 matmul on the matrix engine: packed activations (scales [block][token], then int8 rows) times int8 weight rows with
// half-pair block scales; y[token][row] = sum over blocks of dot_int8 * (token scale * weight scale), accumulated in float.
void q8_xmx(const Both& both) {
  constexpr uint32_t m = 40, k = 1024, n = 128, blocks = k / 32, live = 21;
  const Step at{0, live, 1e-6f, 1e7f};
  const Buffer vk_step = test_value(kernel_upload(both.vk, std::span<const Step>(&at, 1)));
  auto ze_step = test_value(ZeBuffer::create(both.ze, sizeof at));
  std::memcpy(ze_step.mapped(), &at, sizeof at);
  auto module = both.module("q8_xmx");
  auto kernel = test_value(module.kernel("q8_xmx"));
  test_require(kernel.info().spill_bytes == 0, "q8_xmx spills");
  for (uint32_t seed = 0; seed < 3; ++seed) {
    std::mt19937 rng(150 + seed);
    std::vector<uint32_t> packed(m * blocks + m * k / 4), weights(n * k / 4), scales(n * blocks / 2);
    const auto small = noise(m * blocks, 151 + seed, 0.05f);
    for (uint32_t i = 0; i < m * blocks; ++i) packed[i] = std::bit_cast<uint32_t>(std::fabs(small[i]) + 0.001f);
    for (uint32_t i = m * blocks; i < packed.size(); ++i) packed[i] = rng();
    for (auto& word : weights) word = rng();
    auto half = [&] { return uint32_t(rng() & 0x8000u) | ((8u + rng() % 8u) << 10) | (rng() & 0x3FFu); };  // finite halves
    for (auto& word : scales) word = half() | (half() << 16);
    auto upload = [&](const std::vector<uint32_t>& v) {
      auto vk = test_value(kernel_upload(both.vk, std::span<const uint32_t>(v)));
      auto ze = test_value(ZeBuffer::create(both.ze, v.size() * 4));
      std::memcpy(ze.mapped(), v.data(), v.size() * 4);
      return std::make_pair(std::move(vk), std::move(ze));
    };
    auto [packed_vk, packed_ze] = upload(packed);
    auto [weights_vk, weights_ze] = upload(weights);
    auto [scales_vk, scales_ze] = upload(scales);
    Pair y(both, std::vector<float>(m * n, 0.f));
    auto vulkan = test_value(KernelBatch::create(both.vk, 1));
    test_ok(vulkan.add("xmx", "qwen35_q8_xmx", {m, k, n, 1, 1}, {(m + 15) / 16, (n + 63) / 64, 1},
                       {{0, packed_vk}, {1, weights_vk}, {2, scales_vk}, {3, y.vk, true}, {10, vk_step}}));
    test_ok(vulkan.prepare()); test_ok(vulkan.run());
    auto level_zero = test_value(ZeBatch::create(both.ze, 1));
    test_ok(level_zero.add("xmx", kernel, {(m + 15) / 16, (n + 127) / 128, 1}, {64, 1, 1},
                           {packed_ze, weights_ze, scales_ze, y.ze, ze_step, ZeArg::u32(m), ZeArg::u32(k), ZeArg::u32(n)}));
    test_ok(level_zero.prepare()); test_ok(level_zero.run());
    test_require(std::memcmp(y.vk.mapped(), y.ze.mapped(), y.vk.size()) == 0, "q8_xmx: Level Zero output differs from Vulkan");
    bool written = true, padding = true;
    for (uint32_t i = 0; i < live * n; ++i) written = written && y.ze.data<float>()[i] != 0.f;
    for (uint32_t i = live * n; i < m * n; ++i) padding = padding && y.ze.data<float>()[i] == 0.f;
    test_require(written && padding, "q8_xmx left live rows empty or wrote into padding rows");
  }
}

// Causal grouped-query attention over a run of key chunks per segment; the partials (sums, peak, total) must match exactly.
// `tokens` per group is 1 (128 work-items) or 4 (256); `first` places the live rows deep enough to cross chunks and segments.
void attn(const Both& both, const char* name, uint32_t per_group, uint32_t segments, uint32_t first, uint32_t heads) {
  constexpr uint32_t d = 256, kv = 2;
  const Step at{first, kLive, 1e-6f, 1e7f};
  const Buffer vk_step = test_value(kernel_upload(both.vk, std::span<const Step>(&at, 1)));
  auto ze_step = test_value(ZeBuffer::create(both.ze, sizeof at));
  std::memcpy(ze_step.mapped(), &at, sizeof at);
  auto module = both.module(name);
  auto kernel = test_value(module.kernel(name));
  test_require(kernel.info().spill_bytes == 0, std::string(name) + " spills");
  const uint32_t positions = first + kWidth;
  Pair q(both, noise(kWidth * heads * d, 160 + first, 2.f)), keys(both, noise(size_t(positions) * kv * d, 161 + first, .5f)),
      values(both, noise(size_t(positions) * kv * d, 162 + first)), parts(both, std::vector<float>(size_t(kWidth) * heads * segments * (d + 2), 0.f));
  auto vulkan = test_value(KernelBatch::create(both.vk, 1));
  test_ok(vulkan.add("attention", "qwen35_attn", {kWidth, d, heads, kv, per_group}, {(kWidth + per_group - 1) / per_group, kv, segments},
                     {{0, q.vk}, {3, parts.vk, true}, {6, keys.vk}, {7, values.vk}, {10, vk_step}}));
  test_ok(vulkan.prepare()); test_ok(vulkan.run());
  auto level_zero = test_value(ZeBatch::create(both.ze, 1));
  test_ok(level_zero.add("attention", kernel, {(kWidth + per_group - 1) / per_group, kv, segments}, {per_group == 4 ? 256u : 128u, 1, 1},
                         {q.ze, parts.ze, keys.ze, values.ze, ze_step, ZeArg::u32(heads), ZeArg::u32(kv)}));
  test_ok(level_zero.prepare()); test_ok(level_zero.run());
  test_require(std::memcmp(parts.vk.mapped(), parts.ze.mapped(), parts.vk.size()) == 0,
               std::string(name) + ": partials differ from Vulkan (first " + std::to_string(first) + ", segments " + std::to_string(segments) + ")");
  test_require(parts.ze.data<float>()[d] != 0.f, "attention wrote no peak");
}

// Single-token Q8_0 projection (decode and output head): one subgroup of 16 per output row, int8 panels of 16 with a half scale per two panels.
void dense_proj_q8(const Both& both) {
  constexpr uint32_t k = 2048, n = 100, panels = k / 16;
  auto module = both.module("dense_proj_q8");
  auto kernel = test_value(module.kernel("dense_proj_q8"));
  test_require(kernel.info().spill_bytes == 0, "dense_proj_q8 spills");
  for (uint32_t seed = 0; seed < 6; ++seed) {
    std::mt19937 rng(170 + seed);
    std::vector<uint32_t> words(size_t(n) * panels * 4), scales(size_t(n) * panels / 4);
    for (auto& w : words) w = rng();
    auto half = [&] { return uint32_t(rng() & 0x8000u) | ((8u + rng() % 8u) << 10) | (rng() & 0x3FFu); };
    for (auto& s : scales) s = half() | (half() << 16);
    Pair x(both, noise(k, 171 + seed, 3.f)), y(both, std::vector<float>(n, 0.f));
    auto vk_words = test_value(kernel_upload(both.vk, std::span<const uint32_t>(words)));
    auto vk_scales = test_value(kernel_upload(both.vk, std::span<const uint32_t>(scales)));
    auto ze_words = test_value(ZeBuffer::create(both.ze, words.size() * 4));
    auto ze_scales = test_value(ZeBuffer::create(both.ze, scales.size() * 4));
    std::memcpy(ze_words.mapped(), words.data(), words.size() * 4);
    std::memcpy(ze_scales.mapped(), scales.data(), scales.size() * 4);
    auto vulkan = test_value(KernelBatch::create(both.vk, 1));
    test_ok(vulkan.add("proj", "dense_proj", {1, k, n, 1, 8}, {(n + 7) / 8, 1, 1},
                       {{0, x.vk}, {1, vk_words}, {2, vk_scales}, {3, y.vk, true}}));
    test_ok(vulkan.prepare()); test_ok(vulkan.run());
    auto level_zero = test_value(ZeBatch::create(both.ze, 1));
    test_ok(level_zero.add("proj", kernel, {(n + 7) / 8, 1, 1}, {128, 1, 1},
                           {x.ze, ze_words, ze_scales, y.ze, ZeArg::u32(k), ZeArg::u32(n)}));
    test_ok(level_zero.prepare()); test_ok(level_zero.run());
    test_require(std::memcmp(y.vk.mapped(), y.ze.mapped(), y.vk.size()) == 0, "dense_proj_q8: Level Zero output differs from Vulkan");
    bool written = true;
    for (uint32_t i = 0; i < n; ++i) written = written && y.ze.data<float>()[i] != 0.f;
    test_require(written, "dense_proj_q8 left rows empty");
  }
}

// Token embedding: y[token] = dequantized Q8_0 row ids[token] of the table (row-major int8, half scale per 32-weight block).
// The Level Zero kernel takes a plain array of token ids; the Vulkan kernel needs its four-word header before them.
void embedding(const Both& both) {
  constexpr uint32_t m = 6, k = 1024, n = 300, blocks = k / 32;
  auto module = both.module("embedding");
  auto kernel = test_value(module.kernel("embedding"));
  test_require(kernel.info().spill_bytes == 0, "embedding spills");
  std::mt19937 rng(180);
  std::vector<uint32_t> words(size_t(n) * k / 4), scales(size_t(n) * blocks / 2), ids(m), header(4 + 4 * ((m + 3) / 4), 0);
  for (auto& w : words) w = rng();
  auto half = [&] { return uint32_t(rng() & 0x8000u) | ((8u + rng() % 8u) << 10) | (rng() & 0x3FFu); };
  for (auto& s : scales) s = half() | (half() << 16);
  for (uint32_t i = 0; i < m; ++i) header[4 + i] = ids[i] = rng() % n;
  auto vk_header = test_value(kernel_upload(both.vk, std::span<const uint32_t>(header)));
  auto vk_words = test_value(kernel_upload(both.vk, std::span<const uint32_t>(words)));
  auto vk_scales = test_value(kernel_upload(both.vk, std::span<const uint32_t>(scales)));
  const std::vector<float> unused(4, 0.f);
  auto vk_unused = test_value(kernel_upload(both.vk, std::span<const float>(unused)));
  auto make = [&](const std::vector<uint32_t>& v) { auto b = test_value(ZeBuffer::create(both.ze, v.size() * 4)); std::memcpy(b.mapped(), v.data(), v.size() * 4); return b; };
  auto ze_ids = make(ids), ze_words = make(words), ze_scales = make(scales);
  Pair y(both, std::vector<float>(m * k, 0.f));
  auto vulkan = test_value(KernelBatch::create(both.vk, 1));
  test_ok(vulkan.add("embed", "embedding_norm", {m, k, n, 1, 1}, {m, 1, 1},
                     {{0, vk_header}, {1, vk_words}, {2, vk_scales}, {3, y.vk, true}, {4, vk_unused}, {5, vk_unused}, {11, vk_unused}}));
  test_ok(vulkan.prepare()); test_ok(vulkan.run());
  auto level_zero = test_value(ZeBatch::create(both.ze, 1));
  test_ok(level_zero.add("embed", kernel, {m, 1, 1}, {128, 1, 1}, {ze_ids, ze_words, ze_scales, y.ze, ZeArg::u32(m), ZeArg::u32(k), ZeArg::u32(n)}));
  test_ok(level_zero.prepare()); test_ok(level_zero.run());
  test_require(std::memcmp(y.vk.mapped(), y.ze.mapped(), y.vk.size()) == 0, "embedding: Level Zero output differs from Vulkan");
  test_require(y.ze.data<float>()[0] != 0.f && y.ze.data<float>()[(m - 1) * k + 5] != 0.f, "embedding left rows empty");
}

// Greedy selection over logits in two passes: per-tile best (id, bits) pairs, then the merge into one token id (-1: none or poisoned).
void greedy(const Both& both) {
  constexpr uint32_t vocab = 5000, tiles = (vocab + 1023) / 1024;
  auto module = both.module("greedy");
  auto kernel = test_value(module.kernel("greedy"));
  test_require(kernel.info().spill_bytes == 0, "greedy spills");
  const std::vector<float> one(4, 0.f);
  auto vk_step = test_value(kernel_upload(both.vk, std::span<const float>(one)));
  for (uint32_t scenario = 0; scenario < 6; ++scenario) {
    auto logits = noise(vocab, 190 + scenario, 5.f);
    if (scenario == 1) for (uint32_t i = 0; i < vocab; i += 3) logits[i] = -std::numeric_limits<float>::infinity();
    if (scenario == 2) { logits[4000] = 9.f; logits[1500] = 9.f; logits[3] = 9.f; }                        // ties keep the lowest id
    if (scenario == 3) std::fill(logits.begin(), logits.end(), -std::numeric_limits<float>::infinity());  // nothing selectable
    if (scenario == 4) logits[2222] = std::numeric_limits<float>::quiet_NaN();                             // poisons the row
    if (scenario == 5) { logits[10] = 0.f; logits[11] = -0.f; std::fill(logits.begin() + 12, logits.end(), -1.f); logits[0] = -1.f; }  // zero signs tie
    Pair l(both, logits), partial(both, std::vector<float>(tiles * 2, 0.f)), result(both, std::vector<float>(1, 0.f));
    auto vulkan = test_value(KernelBatch::create(both.vk, 2));
    test_ok(vulkan.add("partials", "inkling_greedy", {1, vocab, vocab, 1, 0}, {tiles, 1, 1}, {{0, l.vk}, {1, partial.vk, true}, {10, vk_step}}));
    test_ok(vulkan.add("merge", "inkling_greedy", {1, vocab, vocab, 1, 1}, {1, 1, 1}, {{1, partial.vk}, {2, result.vk, true}, {10, vk_step}}));
    test_ok(vulkan.prepare()); test_ok(vulkan.run());
    auto level_zero = test_value(ZeBatch::create(both.ze, 2));
    test_ok(level_zero.add("partials", kernel, {tiles, 1, 1}, {128, 1, 1},
                           {l.ze, partial.ze, result.ze, ZeArg::u32(vocab), ZeArg::u32(0), ZeArg::u32(tiles)}));
    test_ok(level_zero.add("merge", kernel, {1, 1, 1}, {128, 1, 1},
                           {l.ze, partial.ze, result.ze, ZeArg::u32(vocab), ZeArg::u32(1), ZeArg::u32(tiles)}));
    test_ok(level_zero.prepare()); test_ok(level_zero.run());
    test_require(std::memcmp(partial.vk.mapped(), partial.ze.mapped(), partial.vk.size()) == 0, "greedy: tile partials differ from Vulkan");
    test_require(std::memcmp(result.vk.mapped(), result.ze.mapped(), result.vk.size()) == 0, "greedy: selected token differs from Vulkan");
  }
}

// Int8 activation pack: block scales [block][token], then four int8 per word; padding rows
// are zero-filled. FLAGS 3 folds SiLU(x) * up into the pack.
void q8_pack(const Both& both, const Buffer& vk_step, const ZeBuffer& ze_step) {
  constexpr uint32_t m = 40, k = 1024, blocks = k / 32;
  auto module = both.module("q8_pack");
  auto kernel = test_value(module.kernel("q8_pack"));
  test_require(kernel.info().spill_bytes == 0, "q8_pack spills");
  for (uint32_t seed = 0; seed < 8; ++seed) for (uint32_t flags : {1u, 3u}) {
    Pair x(both, noise(m * k, 60 + flags, 4.f)), up(both, noise(m * k, 61, 2.f));
    const std::vector<float> empty(m * (blocks + k / 4), 0.f);
    Pair packed(both, empty);
    auto vulkan = test_value(KernelBatch::create(both.vk, 1));
    test_ok(vulkan.add("pack", "qwen35_q8_pack", {m, k, 1, 1, flags}, {(m * blocks + 127) / 128, 1, 1},
                       {{0, x.vk}, {1, up.vk}, {3, packed.vk, true}, {10, vk_step}}));
    test_ok(vulkan.prepare()); test_ok(vulkan.run());
    auto level_zero = test_value(ZeBatch::create(both.ze, 1));
    test_ok(level_zero.add("pack", kernel, {(m * blocks + 127) / 128, 1, 1}, {128, 1, 1},
                           {x.ze, up.ze, packed.ze, ze_step, ZeArg::u32(m), ZeArg::u32(k), ZeArg::u32(flags)}));
    test_ok(level_zero.prepare()); test_ok(level_zero.run());
    same_bits(packed, empty.size(), flags == 1 ? "q8_pack" : "q8_pack with SwiGLU");
    // Live rows carry scales and int8 words; rows past the live count are zero.
    const auto* words = packed.ze.data<uint32_t>();
    bool scaled = true, empty_rows = true;
    for (uint32_t block = 0; block < blocks; ++block) {
      for (uint32_t token = 0; token < m; ++token)
        (token < kLive ? scaled = scaled && words[block * m + token] != 0 : empty_rows = empty_rows && words[block * m + token] == 0);
    }
    test_require(scaled && empty_rows, "pack scales: live rows must be set and padding rows zero");
  }
}
}

int main(int argc, char** argv) {
  test_require(argc == 2, "usage: ze_parity_test <module directory>");
  auto vk = test_value(VkDeviceContext::create(false));
  auto ze = test_value(ZeContext::create());
  const Both both{vk, *ze, argv[1]};
  const Step step;
  const Buffer vk_step = test_value(kernel_upload(vk, std::span<const Step>(&step, 1)));
  auto ze_step = test_value(ZeBuffer::create(*ze, sizeof step));
  std::memcpy(ze_step.mapped(), &step, sizeof step);
  swiglu(both, vk_step, ze_step);
  q8_pack(both, vk_step, ze_step);
  norm(both, vk_step, ze_step);
  conv(both, vk_step, ze_step);
  conv_commit(both, vk_step, ze_step);
  gdn_out(both, vk_step, ze_step);
  attn_merge(both, vk_step, ze_step);
  attn_prep(both);
  gdn_commit(both, vk_step, ze_step);
  gdn(both, vk_step, ze_step);
  q8_xmx(both);
  dense_proj_q8(both);
  embedding(both);
  greedy(both);
  for (uint32_t first : {0u, 63u, 130u}) for (uint32_t heads : {2u, 4u, 8u}) {
    attn(both, "attn1", 1, 1, first, heads); attn(both, "attn1", 1, 3, first, heads); attn(both, "attn4", 4, 1, first, heads);
  }
}

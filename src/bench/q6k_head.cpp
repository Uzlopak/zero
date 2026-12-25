#include "runner/kernel.hpp"
#include "ze/batch.hpp"
#include <algorithm>
#include <array>
#include <cmath>
#include <cstdint>
#include <cstring>
#include <format>
#include <iostream>
#include <random>
#include <vector>

namespace {
using namespace zero;
constexpr uint32_t width = 2048, vocab = 248320;
constexpr size_t block_bytes = 212, blocks = size_t(vocab) * (width / 256);
constexpr size_t weight_bytes = blocks * block_bytes, guard_words = 32;
constexpr uint32_t guard = 0xa5a5a5a5u;

struct Arm {
  Qwen4ZeKernel kernel;
  ZeBuffer output, best;
  ZeBatch batch;
};

[[nodiscard]] Result<Arm> make_arm(ZeContext& ctx, const char* dir, const ZeBuffer& input,
                                    const ZeBuffer& weights, uint32_t sentinel) {
  ZERO_ASSIGN(kernel, Qwen4ZeKernel::load(ctx, dir, "dense_q6k_head"));
  const auto& info = kernel.kernel.info();
  std::cerr << std::format("{} subgroup={} registers={} slm={} spill={} private={} grid={} group=64\n",
                           dir, info.subgroup_size, info.registers, info.local_bytes, info.spill_bytes,
                           info.private_bytes, vocab / 8);
  if (info.subgroup_size != 8 || info.spill_bytes || info.private_bytes)
    return failure("unexpected Q6_K head resources", ErrorCode::validation);
  ZERO_ASSIGN(output, ZeBuffer::create(ctx, (size_t(vocab) + guard_words) * 4, ZeMemory::device_unfilled));
  std::vector<uint32_t> initial(size_t(vocab) + guard_words, sentinel);
  std::fill(initial.begin() + vocab, initial.end(), guard);
  ZERO_CHECK(ctx.copy(output.mapped(), initial.data(), output.size()));
  ZERO_ASSIGN(best, ZeBuffer::create(ctx, 8, ZeMemory::device));
  ZERO_ASSIGN(batch, ZeBatch::create(ctx, 1));
  ZERO_CHECK(batch.add("dense_q6k_head", kernel.kernel, {vocab / 8, 1, 1}, {64, 1, 1},
                       {input, weights, output, ZeArg::u32(width), ZeArg::u32(vocab), best}));
  ZERO_CHECK(batch.prepare());
  return Arm{std::move(kernel), std::move(output), std::move(best), std::move(batch)};
}

[[nodiscard]] Status compare(ZeContext& ctx, const Arm& a, const Arm& b) {
  std::vector<uint32_t> x(size_t(vocab) + guard_words), y(x.size());
  ZERO_CHECK(ctx.copy(x.data(), a.output.mapped(), a.output.size()));
  ZERO_CHECK(ctx.copy(y.data(), b.output.mapped(), b.output.size()));
  for (size_t i = 0; i < vocab; ++i) {
    if (x[i] != y[i])
      return failure(std::format("logit {} differs baseline={:08x} candidate={:08x}", i, x[i], y[i]),
                     ErrorCode::validation);
    float f;
    std::memcpy(&f, &x[i], 4);
    if (!std::isfinite(f)) return failure("non-finite logit", ErrorCode::validation);
  }
  if (!std::all_of(x.begin() + vocab, x.end(), [](uint32_t v) { return v == guard; }) ||
      !std::all_of(y.begin() + vocab, y.end(), [](uint32_t v) { return v == guard; }))
    return failure("logit guard overwritten", ErrorCode::validation);
  if (std::all_of(x.begin(), x.begin() + vocab, [](uint32_t v) { return (v & 0x7fffffffu) == 0; }))
    return failure("all logits are zero", ErrorCode::validation);
  return {};
}

[[nodiscard]] Status run(int argc, char** argv) {
  if (argc != 3) return failure("usage: q6k_head_bench BASE_KERNEL_DIR CANDIDATE_KERNEL_DIR");
  ZERO_ASSIGN(ctx, ZeContext::create());
  std::mt19937 rng(61);
  std::vector<float> input(width);
  for (auto& value : input) value = float(int(rng() % 2001) - 1000) / 1000.f;
  std::vector<uint8_t> packed(weight_bytes);
  for (size_t i = 0; i < blocks; ++i) {
    auto* p = packed.data() + i * block_bytes;
    for (size_t j = 0; j < 208; j += 4) {
      const uint32_t bits = uint32_t(rng());
      std::memcpy(p + j, &bits, 4);
    }
    const _Float16 scale = _Float16(0.00002f * float(1 + rng() % 3));
    std::memcpy(p + 208, &scale, 2);
    p[210] = p[211] = 0;
  }
  ZERO_ASSIGN(x, ZeBuffer::create(*ctx, input.size() * 4, ZeMemory::device_unfilled));
  ZERO_ASSIGN(weights, ZeBuffer::create(*ctx, weight_bytes, ZeMemory::device_unfilled));
  ZERO_CHECK(ctx->copy(x.mapped(), input.data(), x.size()));
  ZERO_CHECK(ctx->copy(weights.mapped(), packed.data(), packed.size()));
  packed.clear();
  packed.shrink_to_fit();
  ZERO_ASSIGN(base, make_arm(*ctx, argv[1], x, weights, 0x7fc00001u));
  ZERO_ASSIGN(trial, make_arm(*ctx, argv[2], x, weights, 0x7fc00002u));
  const size_t shared_bytes = x.size() + weights.size();
  const size_t arm_bytes = base.output.size();
  std::cerr << std::format("device_buffer_payload shared_input={} shared_weights={} shared_total={} "
                           "baseline_output={} candidate_output={} peak_live_total={} bytes\n",
                           x.size(), weights.size(), shared_bytes, arm_bytes, trial.output.size(),
                           shared_bytes + arm_bytes + trial.output.size());
  std::cerr << "SLM bytes are per workgroup; private bytes and register counts are per thread. "
               "Device payload excludes kernel modules, runtime allocations, and host fixture storage.\n";
  ZERO_CHECK(base.batch.run());
  ZERO_CHECK(trial.batch.run());
  ZERO_CHECK(compare(*ctx, base, trial));
  std::array<Arm*, 2> arms{&base, &trial};
  std::cout << "phase,rep,order,arm,gpu_us\n";
  for (unsigned rep = 0; rep < 24; ++rep) {
    for (unsigned order = 0; order < 2; ++order) {
      const unsigned index = rep % 2 ? 1 - order : order;
      ZERO_CHECK(arms[index]->batch.run(true));
      ZERO_ASSIGN(times, arms[index]->batch.timings());
      if (times.dispatch_ms.size() != 1) return failure("unexpected event timing count", ErrorCode::validation);
      std::cout << std::format("{},{},{},{},{:.6f}\n", rep < 4 ? "warmup" : "sample", rep, order,
                               index ? "candidate" : "baseline", times.dispatch_ms[0] * 1000);
    }
  }
  ZERO_CHECK(compare(*ctx, base, trial));
  return {};
}
} // namespace
int main(int argc, char** argv) {
  const auto status = run(argc, argv);
  if (!status) std::cerr << "q6k_head_bench: " << status.error().message << '\n';
  return status ? 0 : 1;
}

#pragma once
#include "non_moe_gpu.hpp"

namespace zero {
// Host-written before each submission; mirrors Params in inkling_sample.comp.
struct SampleParams {
  float inverse_fraction, top_p, draw;
  int32_t inverse_exponent;
};
// Temperature must be positive: zero is the greedy argmax, which needs no draw.
[[nodiscard]] Result<SampleParams> sample_params(double temperature, double top_p, double uniform);
// With temperature 1, this top-p keeps only the best score: greedy selection.
inline constexpr double kGreedyTopP = 1e-30;

// One row of a batched logits buffer: row r starts at r * stride, reads params
// entry r and writes result entry r. With `argmax`, entry r of that buffer is
// the row's greedy token; otherwise a greedy merge writes the sampler's state.
struct GpuSampleRow {
  uint32_t row = 0, stride = 0;
  const Buffer* argmax = nullptr;
  // Recorded contract: every replay supplies top_p == 1. A mismatched replay
  // produces -1, rather than silently drawing from the wrong distribution.
  bool full_distribution = false;
};

// Temperature and top-p token selection on the GPU. An argmax pass over the same
// visible logits writes argmax() first. The draw keeps the nucleus of the CPU
// reference (ties by lowest ID) and maps the uniform number through it in
// token-ID order. Invalid or fully masked logits select -1.
class GpuSampler {
 public:
  [[nodiscard]] static Result<GpuSampler> create(VkDeviceContext&, uint32_t vocab);
  // Parallel rows need one sampler each; params holds SampleParams entries.
  [[nodiscard]] Status record(KernelBatch&, const Buffer& logits, const Buffer& params,
                             const Buffer& output, GpuSampleRow = {}) const;
  const Buffer& argmax() const { return state_; }

 private:
  GpuSampler(uint32_t vocab, Buffer state, Buffer partials)
      : vocab_(vocab), state_(std::move(state)), partials_(std::move(partials)) {}
  uint32_t vocab_;
  Buffer state_, partials_;
};

bool run_gpu_sampler_tests();
}

#pragma once
#include "non_moe_gpu.hpp"

namespace zero {
// Host-written before each submission; mirrors Params in inkling_sample.comp.
struct SampleParams {
  float inverse_temperature, top_p, draw;
  uint32_t reserved;
};
// Temperature must be positive: zero is the greedy argmax, which needs no draw.
[[nodiscard]] Result<SampleParams> sample_params(double temperature, double top_p, double uniform);

// Temperature and top-p token selection on the GPU. An argmax pass over the same
// visible logits writes argmax() first. The draw keeps the nucleus of the CPU
// reference (ties by lowest ID) and maps the uniform number through it in
// token-ID order. Invalid or fully masked logits select -1.
class GpuSampler {
 public:
  [[nodiscard]] static Result<GpuSampler> create(VkDeviceContext&, uint32_t vocab);
  [[nodiscard]] Status record(KernelBatch&, const Buffer& logits, const Buffer& params,
                             const Buffer& output) const;
  const Buffer& argmax() const { return state_; }

 private:
  GpuSampler(uint32_t vocab, Buffer state, Buffer partials)
      : vocab_(vocab), state_(std::move(state)), partials_(std::move(partials)) {}
  uint32_t vocab_;
  Buffer state_, partials_;
};

bool run_gpu_sampler_tests();
}

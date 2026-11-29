#pragma once

#include "vk_buffer.hpp"
#include <array>
#include <span>

namespace zero {
class KernelBatch;

struct ModelMoeSpec {
  uint32_t hidden, intermediate, experts, top;
  float beta, linear_beta, route_scale;
};

struct ModelMoeInputs {
  // Raw GGUF projection rows, grouped by expert. Gate rows precede up rows.
  std::span<const uint8_t> gate_up, down;
  // Router rows are [expert][hidden]. Bias and scales are indexed by expert.
  std::span<const float> router, bias, gate_scale, down_scale;
  bool q8 = false;  // Both projections use Q8_0. The default is NVFP4.
};

struct ModelMoeRoute {
  uint32_t expert;
  float weight;
};

struct ModelMoeScratch {
  ModelMoeScratch(VkDeviceContext&, ModelMoeSpec);
  uint32_t active_experts() const { return spec_.top; }
  // Mapped routing records are readable after the batch completes.
  std::span<const ModelMoeRoute> routes() const;

 private:
  friend class ModelMoeWeights;
  ModelMoeSpec spec_;
  Buffer routes_, handoff_, partials_;
};

class ModelMoeWeights {
 public:
  ModelMoeWeights(VkDeviceContext&, ModelMoeSpec, ModelMoeInputs);
  // The input supplies one normalized FP32 row. Keep weights and buffers
  // alive through the batch; execution overwrites the FP32 output row.
  void record(KernelBatch&, const Buffer& input, const Buffer& output, ModelMoeScratch&) const;

 private:
  struct Projection {
    std::array<Buffer, 4> buffers;
    uint32_t specialization = 0;
    size_t expert_bytes = 0;

    void upload(VkDeviceContext&, std::span<const uint8_t>, uint32_t columns,
                size_t rows, uint32_t experts, bool q8);
    const Buffer& binding(size_t) const;
  };

  ModelMoeSpec spec_;
  Projection gate_up_, down_;
  Buffer router_, bias_, gate_scale_, down_scale_, params_;
};
}

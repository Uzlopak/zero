#pragma once

#include "vk_buffer.hpp"
#include "status.hpp"
#include <array>
#include <memory>
#include <span>
#include <vector>

namespace zero {
class KernelBatch;
class WeightRepack;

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
  WeightRepack* repack = nullptr;  // Borrowed one-shot GGUF preparation engine.
};

struct ModelMoeRoute {
  uint32_t expert;
  float weight;
};

// Optional fused tail consumes routing-order partials and adds the residual.
// Channel/token jobs retain their input window before appending disjoint new
// frames; the recorded dispatch barrier publishes the completed history ring.
struct ModelMoeEpilogue {
  const Buffer* taps;
  Buffer* state;
  const Buffer* residual;
  uint32_t tap_count, ring_frames;
};

// Borrowed M=1 routing descriptors for a boundary producer fused with routing.
// Router rows use BF16 when router_bf16 is set. Buffers remain owned by
// ModelMoeWeights/Scratch and outlive recorded replay.
struct ModelMoeRouting {
  ModelMoeSpec spec;
  const Buffer *router, *bias, *params, *logits, *routes, *error;
  bool router_bf16=false;
};

struct ModelMoeScratch {
  enum class InputPacking { automatic, tokens };
  // Projection intermediates are temporary within a KernelBatch. A compatible
  // scratch shares their ownership; buffer hazards order producers and consumers.
  [[nodiscard]] static Result<ModelMoeScratch> create(VkDeviceContext&, ModelMoeSpec, uint32_t batch = 1,
      const ModelMoeScratch* share_workspace = nullptr,bool packed_prefill = false,
      InputPacking input_packing = InputPacking::automatic);
  uint32_t active_experts() const { return spec_.top; }
  // Mapped [batch][top] routes are readable after completion. Inactive rows
  // have expert UINT32_MAX and zero weight.
  std::span<const ModelMoeRoute> routes() const;
  // Route slots using scalar arithmetic in the last batched XMX submission:
  // single-token experts and inexact rows. Gathered prefill handles
  // inexact rows inside its projection dispatches; these accessors report them.
  std::span<const uint32_t> gate_direct_slots() const;
  std::span<const uint32_t> down_direct_slots() const;

 private:
  ModelMoeScratch() = default;
  [[nodiscard]] Status initialize(VkDeviceContext&, ModelMoeSpec, uint32_t, const ModelMoeScratch*,bool,InputPacking);
  friend class ModelMoeWeights;
  ModelMoeSpec spec_;
  uint32_t batch_;
  uint32_t decode_gate_subgroup_ = 8;
  uint32_t decode_xmx_splits_ = 0;
  uint32_t decode_xmx_workgroup_ = 64;
  bool decode_route_pack_ = false;
  bool gathered_ = false, fused_packing_ = false, token_input_ = false, inline_fallback_ = false;
  Buffer routes_, full_step_, logits_, routing_arrivals_;
  struct Workspace { VkDevice device{}; Buffer input, handoff, gate_output, partials; };
  std::shared_ptr<Workspace> workspace_;
  Buffer jobs_, invalid_input_, invalid_handoff_;
  Buffer xmx_launch_, gate_fallback_, down_fallback_;
  Buffer window_tickets_;
  mutable std::vector<uint32_t> gate_direct_, down_direct_;
};

class ModelMoeWeights {
 public:
  [[nodiscard]] static Result<ModelMoeWeights> create(VkDeviceContext&, ModelMoeSpec, ModelMoeInputs);
  bool q8() const { return q8_; }
  // Input and output are [batch][hidden] FP32. Batched execution reads the
  // active count from std430 step word 1, or uses every row when step is null.
  // Only active output rows are written. Keep the buffers alive through the batch.
  // An optional uint32_t error word accumulates nonfinite route failures.
  [[nodiscard]] Status record(KernelBatch&, const Buffer& input, const Buffer& output, ModelMoeScratch&,
              const Buffer* step = nullptr, const Buffer* route_error = nullptr,
              const ModelMoeEpilogue* epilogue = nullptr, bool routing_ready = false) const;
  [[nodiscard]] Result<ModelMoeRouting> routing(ModelMoeScratch&, const Buffer* error) const;

 private:
  ModelMoeWeights() = default;
  [[nodiscard]] Status prepare_router(VkDeviceContext&, std::span<const float>);
  bool decode_xmx_enabled(const ModelMoeScratch&) const;
  [[nodiscard]] Status record_router(KernelBatch&, const Buffer& input, ModelMoeScratch&,
      const Buffer& active, const Buffer* error) const;
  [[nodiscard]] Status record_window_down(KernelBatch&,const Buffer& output,ModelMoeScratch&,
      const Buffer& active,const Buffer& packed,const Buffer& flags,const ModelMoeEpilogue&) const;
  [[nodiscard]] Status initialize(VkDeviceContext&, ModelMoeSpec, ModelMoeInputs);
  struct Projection {
    std::array<Buffer, 4> buffers;
    uint32_t specialization = 0;
    size_t expert_bytes = 0;

    [[nodiscard]] Status upload(VkDeviceContext&, std::span<const uint8_t>, uint32_t columns,
                size_t rows, uint32_t experts, bool q8, bool packed, bool gate, WeightRepack* repack);
    const Buffer& binding(size_t) const;
  };

  ModelMoeSpec spec_;
  bool xmx_layout_ = false, q8_ = false, packed_simd8_ = false, down_decode_ = false;
  Projection gate_up_, down_;
  bool router_bf16_=false;
  Buffer router_, bias_, gate_scale_, down_scale_, params_;

};
}

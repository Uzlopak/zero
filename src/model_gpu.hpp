#pragma once

#include "model_weights.hpp"

namespace zero {
struct ModelState {
  Buffer keys, values, position;
  std::array<Buffer, 4> convolution;
  ModelState(VkDeviceContext&, const ModelConfig&, uint32_t physical, uint32_t positions);
};

class ModelGpu {
 public:
  ModelGpu(VkDeviceContext&, KernelBatch&, const ModelConfig&, const Buffer& step, uint32_t batch,
           bool staged_projections = false);
  const Buffer& allocate(size_t values);
  const Buffer& dense(std::string, const Buffer&, ModelMatrix, uint32_t m = 0, bool lm_head = false);
  std::array<const Buffer*, 3> qkv(std::array<const Buffer*, 3>, ModelMatrix,
                                   uint32_t q, uint32_t kv);
  const Buffer& embed(const Buffer& step, const Buffer& greedy, ModelMatrix);
  const Buffer& norm(const Buffer&, uint32_t rows, uint32_t width, const ModelMatrix* weight,
                     std::string name = "rms");
  const Buffer& clip(const Buffer&, uint32_t rows, uint32_t width, float threshold,
                     bool scale_position, const ModelMatrix* weight);
  const Buffer& elementwise(const Buffer&, const Buffer&, bool gate);
  const Buffer& softcap(const Buffer&, uint32_t width, uint32_t rows = 1);
  const Buffer& select_row(const Buffer&, uint32_t width, uint32_t row);
  const Buffer& mix(std::span<const Buffer* const> earlier, const Buffer& current, ModelMatrix queries);
  const Buffer& control(const Buffer&, const Buffer& messages, uint32_t branch,
                         ModelMatrix down, ModelMatrix gain, ModelMatrix forget);
  const Buffer& convolve(const Buffer&, const Buffer&, Buffer& state,
                          uint32_t channels, uint32_t heads = 0, const Buffer* dynamic = nullptr);
  const Buffer& attention(const Buffer& q, const Buffer& k, const Buffer& v,
                           const Buffer& relative, const Buffer& bias, const Buffer& sink,
                           ModelState&, uint32_t physical);
  const Buffer& last_row(const Buffer&);
 private:
  const Buffer& op(std::string, uint32_t mode, const Buffer&, uint32_t width,
                   const Buffer* operand, uint32_t aux = 1);
  Buffer& parameters(float epsilon, float threshold = 0.0f, float cap = 0.0f);
  bool can_stage_q8(uint32_t k, uint32_t n) const;
  void staged_q8(std::string, const Buffer&, ModelMatrix, const Buffer&,
                 uint32_t width, uint32_t weight_offset = 0);
  VkDeviceContext& ctx_;
  KernelBatch& batch_;
  const ModelConfig& c_;
  std::deque<Buffer> storage_;
  const Buffer& step_;
  const uint32_t m_;
  const bool staged_projections_;
  const Buffer& norm_parameters_;
  const Buffer& mix_parameters_;
};
}

#pragma once
#include "model_weights.hpp"
namespace zero {
struct Q8Int8BatchView {
  const Buffer& coefficients;
  const Buffer& scale;
  uint32_t rows{},k{};
};
struct Q8Int8BatchInput {
  Buffer coefficients,scale;
  uint32_t rows{},k{};
  operator Q8Int8BatchView() const { return {coefficients,scale,rows,k}; }
};
// Numerical prototype: three residual planes per token, paired into eight
// matrix rows. CPU preparation/upload is excluded from kernel measurements.
[[nodiscard]] Result<Q8Int8BatchInput> upload_q8_int8_batch(VkDeviceContext&,
    std::span<const float>,uint32_t rows,uint32_t k);
[[nodiscard]] Status record_q8_int8_batch(KernelBatch&,Q8Int8BatchView,
    const Buffer& tiled_weights,uint32_t n,const Buffer& parameters,const Buffer& logits,
    const Buffer& step,uint32_t splits=8,uint32_t workgroup=128,const Buffer* plain_scales=nullptr);
[[nodiscard]] Status prepare_q8_int8_batch(KernelBatch&,const Buffer& input,Q8Int8BatchView,
    const Buffer& step,const Buffer& admitted_step,const Buffer& fallback_step);
}

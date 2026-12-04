#pragma once
#include "model_weights.hpp"
namespace zero {
struct Q8Int8Input {
  Buffer coefficients,scale;
};
// Numerical prototype: CPU preparation is outside timing. K32 groups hold
// eight rows of eight packed uint words; rows 0..3 are residual planes and
// rows 4..7 are zero. Plane p has multiplier scale[group] * 2^(-7*p).
[[nodiscard]] Result<Q8Int8Input> upload_q8_int8_input(VkDeviceContext&,std::span<const float>);
[[nodiscard]] Status record_q8_int8_head(KernelBatch&,const Q8Int8Input&,ModelMatrix,
    const Buffer& parameters,const Buffer& logits,uint32_t k_splits=8,uint32_t workgroup=128,
    const Buffer* tiled_weights=nullptr,uint32_t planes=4);
}

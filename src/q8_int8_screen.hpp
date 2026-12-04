#pragma once
#include "model_head_capture.hpp"
#include "q8_head_weights.hpp"
#include <array>
namespace zero {
struct Q8Int8Numerics {
  double activation_error{},quantization_error{},gpu_error{},reference_gpu_error{};
  uint32_t gpu_token{},reference_token{},candidate_token{};
};
// CPU mathematical feasibility only. Neither GPU FP32 reduction error nor
// performance is established by this independent integer-dot simulation.
[[nodiscard]] Result<std::array<Q8Int8Numerics,4>> screen_q8_int8(
    const Q8HeadWeights&,const ModelHeadCapture&);
}

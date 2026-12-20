#pragma once
#include "model/vision.hpp"
#include "ze/batch.hpp"
#include <functional>
#include <optional>
namespace zero::vl {
struct MlpKernels {
  const ZeKernel& norm_pack;
  const ZeKernel& up;
  std::optional<std::reference_wrapper<const ZeKernel>> gelu_pack;
  const ZeKernel& down;
};
struct MlpWeights { const ZeBuffer& norm_scale; const ZeBuffer& norm_bias; const ZeBuffer& up; const ZeBuffer& up_bias; const ZeBuffer& down; const ZeBuffer& down_bias; };
// P=4*grid.width*grid.height. Residual and output are distinct FP32 [P,1152];
// For vl_mlp_up, scratch0 is FP32 [P,4304] and scratch1 is F16 [P,4304].
// For vl_mlp_up_fused they are F16 [P,4304] and F16 [P,1152], respectively.
// All borrowed buffers and kernels stay live at fixed addresses through replay.
[[nodiscard]] Status record_mlp(ZeContext&,ZeBatch&,VisionGrid,MlpKernels,MlpWeights,
                                 const ZeBuffer& residual,const ZeBuffer& scratch0,const ZeBuffer& scratch1,
                                 const ZeBuffer& output);
}

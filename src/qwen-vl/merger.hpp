#pragma once
#include "model/vision.hpp"
#include "ze/batch.hpp"
namespace zero::vl {
struct MergerKernels { const ZeKernel& norm; const ZeKernel& matmul; const ZeKernel& bias; const ZeKernel& gelu; const ZeKernel& finite; };
struct MergerWeights { const ZeBuffer& norm_scale; const ZeBuffer& norm_bias; const ZeBuffer& up; const ZeBuffer& up_bias; const ZeBuffer& down; const ZeBuffer& down_bias; };
// FP32 [4*R,1152] input; scratch0 and scratch1 each FP32 [R,4608]; FP32
// [R,2048] output; one uint32 finite flag. R=grid.width*grid.height. All
// borrowed storage and kernels remain live at fixed addresses through replay.
[[nodiscard]] Status record_merger(ZeContext&,ZeBatch&,VisionGrid,MergerKernels,MergerWeights,
                                    const ZeBuffer& input,const ZeBuffer& scratch0,const ZeBuffer& scratch1,
                                    const ZeBuffer& output,const ZeBuffer& finite_flag);
}

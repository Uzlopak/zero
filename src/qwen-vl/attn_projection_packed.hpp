#pragma once
#include "model/vision.hpp"
#include "ze/batch.hpp"
namespace zero::vl {
// With input_packed the projection consumes the FP16 attention result directly.
// FP32 fallback paths pack into workspace first. Both buffers must outlive replay.
[[nodiscard]] Status record_attn_projection_packed(ZeContext&,ZeBatch&,const ZeKernel& pack,
    const ZeKernel& project,VisionGrid,const ZeBuffer& input,const ZeBuffer& weight,
    const ZeBuffer& bias,const ZeBuffer& residual,const ZeBuffer& workspace,
    const ZeBuffer& output,uint32_t mode,bool input_packed=false);
}

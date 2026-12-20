#pragma once
#include "model/vision.hpp"
#include "ze/batch.hpp"
namespace zero::vl {
// Packs the captured FP32 attention output to the FP16 values consumed by
// mtmd's projection. Workspace has 2 bytes per channel and must stay live
// through replay; output modes match record_attn_projection.
[[nodiscard]] Status record_attn_projection_packed(ZeContext&,ZeBatch&,const ZeKernel& pack,
    const ZeKernel& project,VisionGrid,const ZeBuffer& input,const ZeBuffer& weight,
    const ZeBuffer& bias,const ZeBuffer& residual,const ZeBuffer& workspace,
    const ZeBuffer& output,uint32_t mode);
}

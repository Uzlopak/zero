#pragma once
#include "qwen-vl/attn_projection_packed.hpp"
namespace zero::vl {
[[nodiscard]] Status record_attn_projection_split(ZeContext&,ZeBatch&,const ZeKernel& pack,
    const ZeKernel& project,const ZeKernel& epilogue,VisionGrid,const ZeBuffer& input,
    const ZeBuffer& weight,const ZeBuffer& bias,const ZeBuffer& residual,const ZeBuffer& workspace,
    const ZeBuffer& output,uint32_t mode);
}

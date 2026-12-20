#pragma once
#include "qwen-vl/merger.hpp"
namespace zero::vl {
struct MergerFusedKernels { const ZeKernel& norm; const ZeKernel& pack; const ZeKernel& matmul_packed; const ZeKernel& input_pack_init; const ZeKernel& bias_finite; };
[[nodiscard]] Status record_merger_fused(ZeContext&,ZeBatch&,VisionGrid,MergerFusedKernels,MergerWeights,
                                          const ZeBuffer& input,const ZeBuffer& scratch0,const ZeBuffer& scratch1,
                                          const ZeBuffer& output,const ZeBuffer& finite_flag);
}

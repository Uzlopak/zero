#pragma once
#include "qwen-vl/merger.hpp"
namespace zero::vl {
struct MergerFusedKernels { const ZeKernel& norm; const ZeKernel& pack; const ZeKernel& matmul_packed; const ZeKernel& input_pack_init; const ZeKernel& bias_finite; };
struct MergerDestination { VisionGrid grid; const ZeBuffer* output; };
[[nodiscard]] Status record_merger_group(ZeContext&,ZeBatch&,std::span<const MergerDestination>,MergerFusedKernels,MergerWeights,
                                          const ZeBuffer& input,const ZeBuffer& scratch0,const ZeBuffer& scratch1,
                                          const ZeBuffer& finite_flag);
[[nodiscard]] Status record_merger_fused(ZeContext&,ZeBatch&,VisionGrid,MergerFusedKernels,MergerWeights,
                                          const ZeBuffer& input,const ZeBuffer& scratch0,const ZeBuffer& scratch1,
                                          const ZeBuffer& output,const ZeBuffer& finite_flag);
}

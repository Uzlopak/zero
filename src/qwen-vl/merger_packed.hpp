#pragma once
#include "qwen-vl/merger.hpp"
namespace zero::vl {
struct MergerPackedKernels { MergerKernels base; const ZeKernel& pack; const ZeKernel& matmul_packed; };
// Same buffers as record_merger; scratch0 is reused for packed GELU after mm.0.
[[nodiscard]] Status record_merger_packed(ZeContext&,ZeBatch&,VisionGrid,MergerPackedKernels,MergerWeights,
                                           const ZeBuffer& input,const ZeBuffer& scratch0,const ZeBuffer& scratch1,
                                           const ZeBuffer& output,const ZeBuffer& finite_flag);
}

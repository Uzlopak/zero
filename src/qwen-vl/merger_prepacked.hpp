#pragma once
#include "qwen-vl/merger_packed.hpp"
namespace zero::vl {
struct MergerPrepackedKernels { MergerKernels base; const ZeKernel& pack; const ZeKernel& matmul_packed; const ZeKernel& input_pack; };
[[nodiscard]] Status record_merger_prepacked(ZeContext&,ZeBatch&,VisionGrid,MergerPrepackedKernels,MergerWeights,
                                              const ZeBuffer& input,const ZeBuffer& scratch0,const ZeBuffer& scratch1,
                                              const ZeBuffer& output,const ZeBuffer& finite_flag);
}

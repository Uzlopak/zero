#pragma once
#include "qwen-vl/projection_batch.hpp"
namespace zero::vl {
// `positions` contains the uploaded overlay_positions; `zero_step` remains zero
// through all replays. Residual is FP32 [prompt tokens,streams,2048]. Each
// device range is pinned by the batch until its final queue drain.
[[nodiscard]] Status record_projection_overlay(ZeContext&,ZeBatch&,const ZeKernel&,const ProjectionBatch&,
                                                const ZeBuffer& positions,const ZeBuffer& zero_step,
                                                const ZeBuffer& residual,uint32_t streams);
}

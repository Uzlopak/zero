#pragma once
#include "model/vision.hpp"
#include "ze/batch.hpp"
namespace zero::vl {
// QKV is FP32 [4*width*height,3,16,72], with Q/K already rotated.
// Output is FP32 [4*width*height,1152]; both buffers must remain live through replay.
// Select vl_attention_small_slm when there are fewer than 32 patch rows.
[[nodiscard]] Status record_attention(ZeContext&, ZeBatch&, const ZeKernel&, VisionGrid,
                                      const ZeBuffer& qkv, const ZeBuffer& output);
}

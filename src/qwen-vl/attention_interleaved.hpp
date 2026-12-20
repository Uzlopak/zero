#pragma once
#include "model/vision.hpp"
#include "ze/batch.hpp"
namespace zero::vl {
// For P=4*width*height and T=ceil(P/128), workspace holds K as
// [16,16*T,40,8] words and V as [16,8*T,9,8,8] words. Padding is zeroed;
// For P>=32 the caller supplies 4*(81920+73728)*T bytes and keeps buffers live
// through replay. For P<32 select vl_attention_small_slm; pack and workspace
// are unused and workspace may be an empty buffer. vl_rope_interleave expects
// unrotated QKV and updates Q in place. vl_attention_packed_out writes FP16.
[[nodiscard]] Status record_attention_interleaved(ZeContext&,ZeBatch&,const ZeKernel& pack,
    const ZeKernel& attention,VisionGrid,const ZeBuffer& qkv,const ZeBuffer& workspace,const ZeBuffer& output);
}

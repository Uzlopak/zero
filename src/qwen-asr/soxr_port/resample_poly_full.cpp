// Derived from libsoxr cr.c and poly-fir0.h, revision 88eeb1a20a1854b47af268e972b2a8122110a924.
// Copyright (c) 2007-2016 robs@users.sourceforge.net. License: LGPL 2.1 or later.
#include "qwen-asr/resample_poly_full.hpp"
#include <cstdint>
namespace zero::asr {
namespace {
bool overlaps(const ZeBuffer& a,const ZeBuffer& b) {
  const auto x=reinterpret_cast<uintptr_t>(a.mapped()),y=reinterpret_cast<uintptr_t>(b.mapped());
  return x<=y ? y-x<a.size() : x-y<b.size();
}
}
Status record_resample_poly_full(ZeBatch& batch,const ZeKernel& kernel,const ZeBuffer& inverse,
                                 const ZeBuffer& coefficients,const ZeBuffer& output,
                                 uint32_t blocks,uint32_t frames) {
  const uint64_t count=(uint64_t(frames)*160+440)/441, live=(uint64_t(frames)*320+441)/882;
  if(!blocks || !frames || !count || uint64_t(blocks)*2048>inverse.size()/4 ||
     (live && ((live-1)*441/160+6)>=uint64_t(blocks)*1488) ||
     coefficients.size()/4<160*12 || output.size()/4<count ||
     reinterpret_cast<uintptr_t>(inverse.mapped())%4 || reinterpret_cast<uintptr_t>(coefficients.mapped())%4 ||
     reinterpret_cast<uintptr_t>(output.mapped())%4 || overlaps(inverse,output) || overlaps(coefficients,output))
    return failure("invalid full polyphase buffers or extent",ErrorCode::validation);
  return batch.add("asr_resample_poly_full",kernel,{static_cast<uint32_t>(1+(count-1)/64),1,1},{64,1,1},
                   {inverse,coefficients,output,ZeArg::u32(static_cast<uint32_t>(live)),ZeArg::u32(static_cast<uint32_t>(count))});
}
}

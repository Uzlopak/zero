// Derived from libsoxr cr.c and PFFFT, revision 88eeb1a20a1854b47af268e972b2a8122110a924.
// Copyright (c) 2007-2016 robs@users.sourceforge.net; LGPL 2.1 or later.
// PFFFT copyright (c) 2013 Julien Pommier, FFTPACK copyright (c) 2004 UCAR.
// See the upstream notices in src/qwen-asr/soxr_port/.
#include "qwen-asr/resample_frame_radf4.hpp"
#include <cstdint>
#include <limits>
namespace zero::asr {
namespace {
bool overlaps(const ZeBuffer& a,const ZeBuffer& b) {
  const auto x=reinterpret_cast<uintptr_t>(a.mapped()),y=reinterpret_cast<uintptr_t>(b.mapped());
  return x<=y ? y-x<a.size() : x-y<b.size();
}
}
Status record_resample_frame_radf4(ZeBatch& batch,const ZeKernel& kernel,const ZeBuffer& input,
                                  const ZeBuffer& output,uint32_t frames,uint32_t channels,
                                  uint32_t blocks,uint32_t advance,uint32_t preload) {
  if(!frames || (channels!=1 && channels!=2) || !blocks ||
     !((advance==1488 && preload==280)||(advance==1468 && preload==290)))
    return failure("invalid fused framing parameters",ErrorCode::validation);
  const uint64_t count=uint64_t(blocks)*2048;
  if(count>std::numeric_limits<uint32_t>::max() || input.size()/2<uint64_t(frames)*channels ||
     output.size()/4<count || reinterpret_cast<uintptr_t>(input.mapped())%2 ||
     reinterpret_cast<uintptr_t>(output.mapped())%4 || overlaps(input,output))
    return failure("fused framing buffers overlap or are too small",ErrorCode::validation);
  return batch.add("asr_resample_frame_radf4",kernel,{blocks*8,1,1},{64,1,1},
                   {input,output,ZeArg::u32(frames),ZeArg::u32(channels),ZeArg::u32(blocks),ZeArg::u32(advance),ZeArg::u32(preload)});
}
}

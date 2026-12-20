// Derived from libsoxr cr.c and poly-fir0.h, revision 88eeb1a20a1854b47af268e972b2a8122110a924.
// Copyright (c) 2007-2016 robs@users.sourceforge.net. License: LGPL 2.1 or later.
// This fixed-rate experiment is not yet a production resampler.
#include "qwen-asr/resample_poly_blocks.hpp"
#include <cstdint>
#include <limits>
namespace zero::asr {
namespace {
bool overlaps(const ZeBuffer& a,const ZeBuffer& b) {
  const auto x=reinterpret_cast<uintptr_t>(a.mapped()),y=reinterpret_cast<uintptr_t>(b.mapped());
  return x<=y ? y-x<a.size() : x-y<b.size();
}
}
Status record_resample_poly_blocks(ZeBatch& batch,const ZeKernel& kernel,const ZeBuffer& inverse,
                                  const ZeBuffer& coefficients,const ZeBuffer& output,
                                  uint32_t blocks,uint32_t first,uint32_t count) {
  if(!blocks || !count || uint64_t(first)+count-1>std::numeric_limits<uint32_t>::max())
    return failure("invalid block-polyphase output range",ErrorCode::validation);
  const uint64_t last=uint64_t(first)+count-1, source_last=last*441/160+6;
  if(uint64_t(blocks)*2048>inverse.size()/4 || source_last>=uint64_t(blocks)*1488 ||
     coefficients.size()/4<160*12 || output.size()/4<count ||
     reinterpret_cast<uintptr_t>(inverse.mapped())%4 || reinterpret_cast<uintptr_t>(coefficients.mapped())%4 ||
     reinterpret_cast<uintptr_t>(output.mapped())%4 || overlaps(inverse,output) || overlaps(coefficients,output))
    return failure("block-polyphase buffers overlap or lack required input",ErrorCode::validation);
  constexpr uint32_t group=64;
  return batch.add("asr_resample_poly_blocks",kernel,{1+(count-1)/group,1,1},{group,1,1},
                   {inverse,coefficients,output,ZeArg::u32(blocks),ZeArg::u32(first),ZeArg::u32(count)});
}
}

// Derived from libsoxr cr.c, revision 88eeb1a20a1854b47af268e972b2a8122110a924.
// Copyright (c) 2007-2016 robs@users.sourceforge.net. License: LGPL 2.1 or later.
// This fixed-rate experiment is not yet a production resampler.
#include "qwen-asr/resample_gather.hpp"
#include <cstdint>
namespace zero::asr {
namespace {
bool overlaps(const ZeBuffer& a,const ZeBuffer& b) {
  const auto x=reinterpret_cast<uintptr_t>(a.mapped()),y=reinterpret_cast<uintptr_t>(b.mapped());
  return x<=y ? y-x<a.size() : x-y<b.size();
}
}
Status record_resample_gather_48000(ZeBatch& batch,const ZeKernel& kernel,const ZeBuffer& inverse,
                                    const ZeBuffer& output,uint32_t blocks,uint32_t frames) {
  if(!blocks || !frames)return failure("invalid 48 kHz gather dimensions",ErrorCode::validation);
  const uint64_t count=(uint64_t(frames)+2)/3,live=(uint64_t(frames)+1)/3;
  if(uint64_t(blocks)*2048>inverse.size()/4 || output.size()/4<count ||
     (live && ((live-1)*3)/1468>=blocks) || reinterpret_cast<uintptr_t>(inverse.mapped())%4 ||
     reinterpret_cast<uintptr_t>(output.mapped())%4 || overlaps(inverse,output))
    return failure("gather buffers overlap or lack required input",ErrorCode::validation);
  constexpr uint32_t group=64;const auto n=static_cast<uint32_t>(count);
  return batch.add("asr_resample_gather_48000",kernel,{1+(n-1)/group,1,1},{group,1,1},
                   {inverse,output,ZeArg::u32(frames),ZeArg::u32(blocks)});
}
}

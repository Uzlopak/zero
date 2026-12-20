// Derived from libsoxr poly-fir0.h and cr.c, revision 88eeb1a20a1854b47af268e972b2a8122110a924.
// Copyright (c) 2007-2016 robs@users.sourceforge.net. License: LGPL 2.1 or later.
// This fixed-rate experiment is not yet a production resampler.
#include "qwen-asr/resample_poly.hpp"
#include <cstdint>
#include <limits>

namespace zero::asr {
namespace {
bool overlaps(const ZeBuffer& a,const ZeBuffer& b) {
  const auto x=reinterpret_cast<uintptr_t>(a.mapped()),y=reinterpret_cast<uintptr_t>(b.mapped());
  return x<=y ? y-x<a.size() : x-y<b.size();
}
}
Status record_resample_poly_44100(ZeBatch& batch,const ZeKernel& kernel,const ZeBuffer& input,
                                 const ZeBuffer& coefficients,const ZeBuffer& output,
                                 uint32_t first,uint32_t count) {
  if(!count || uint64_t(first)+count-1>std::numeric_limits<uint32_t>::max())
    return failure("invalid polyphase output range",ErrorCode::validation);
  const uint64_t last=uint64_t(first)+count-1;
  const uint64_t required=last*441/160+12;
  if(required>input.size()/4 || coefficients.size()/4<160*12 || output.size()/4<count ||
     reinterpret_cast<uintptr_t>(input.mapped())%4 || reinterpret_cast<uintptr_t>(coefficients.mapped())%4 ||
     reinterpret_cast<uintptr_t>(output.mapped())%4 || overlaps(input,output) || overlaps(coefficients,output))
    return failure("polyphase buffers overlap or are too small",ErrorCode::validation);
  constexpr uint32_t group=64;
  return batch.add("asr_resample_poly_44100",kernel,{1+(count-1)/group,1,1},{group,1,1},
                   {input,coefficients,output,ZeArg::u32(first),ZeArg::u32(count)});
}
}

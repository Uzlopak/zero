// Clip-wide peak handling follows the pinned Qwen3-ASR reference. This
// fixed-rate experiment is not yet a production resampler.
#include "qwen-asr/resample_normalize.hpp"
#include <cstdint>
namespace zero::asr {
namespace {
bool overlaps(const ZeBuffer& a,const ZeBuffer& b) {
  const auto x=reinterpret_cast<uintptr_t>(a.mapped()),y=reinterpret_cast<uintptr_t>(b.mapped());
  return x<=y ? y-x<a.size() : x-y<b.size();
}
}
Status record_resample_normalize(ZeBatch& batch,const ZeKernel& maximum,const ZeKernel& scale,
                                const ZeBuffer& waveform,const ZeBuffer& peak,uint32_t count) {
  if(!count || waveform.size()/4<count || peak.size()<4 ||
     reinterpret_cast<uintptr_t>(waveform.mapped())%4 || reinterpret_cast<uintptr_t>(peak.mapped())%4 || overlaps(waveform,peak))
    return failure("normalization buffers overlap or are too small",ErrorCode::validation);
  ZERO_CHECK(batch.add("asr_resample_absmax",maximum,{1,1,1},{256,1,1},{waveform,peak,ZeArg::u32(count)}));
  return batch.add("asr_resample_normalize",scale,{1+(count-1)/64,1,1},{64,1,1},{waveform,peak,ZeArg::u32(count)});
}
}

#include "qwen-asr/resample_features.hpp"
#include "qwen-asr/pcm.hpp"
#include "qwen-asr/resample_frame_radf4.hpp"
#include "qwen-asr/resample_gather.hpp"
#include "qwen-asr/resample_poly_full.hpp"
#include "qwen-asr/resample_normalize.hpp"
#include <limits>
#include <array>
#include <utility>
namespace zero::asr {
namespace {
bool overlaps(const ZeBuffer& a,const ZeBuffer& b) {
  const auto x=reinterpret_cast<uintptr_t>(a.mapped()),y=reinterpret_cast<uintptr_t>(b.mapped());
  return x<=y ? y-x<a.size() : x-y<b.size();
}
}

bool use_resample_radf4_three(uint32_t rate,uint32_t frames) {
  return (rate==44100 || rate==48000) && uint64_t(frames)>=uint64_t(rate)*45;
}
Result<ResampleFeatureShape> resample_feature_shape(uint32_t rate,uint32_t frames) {
  if(!frames || (rate!=16000 && rate!=44100 && rate!=48000)) return failure("unsupported ASR resampling shape",ErrorCode::validation);
  const uint64_t count=(uint64_t(frames)*16000+rate-1)/rate;
  if(count<201 || count>std::numeric_limits<uint32_t>::max() || count/160*201>std::numeric_limits<uint32_t>::max())
    return failure("ASR feature dimensions invalid",ErrorCode::validation);
  if(rate==16000) return ResampleFeatureShape{uint32_t(count),0,0,0};
  const uint64_t live=rate==48000?(uint64_t(frames)+1)/3:(uint64_t(frames)*320+441)/882;
  const uint32_t advance=rate==48000?1468:1488,preload=rate==48000?290:280;
  const uint64_t last=rate==48000?(live-1)*3:(live-1)*441/160+6;
  const uint64_t blocks=last/advance+1;
  if(blocks*2048>std::numeric_limits<uint32_t>::max()) return failure("ASR resampler dimensions invalid",ErrorCode::validation);
  return ResampleFeatureShape{uint32_t(count),uint32_t(blocks),advance,preload};
}
Status record_pcm_features(ZeBatch& batch,const ZeKernel& pcm,const ZeBuffer& input,
                           const FeatureKernels& kernels,const FeatureBuffers& buffers,uint32_t frames,uint32_t channels) {
  ZERO_ASSIGN(shape,resample_feature_shape(16000,frames));
  ZERO_CHECK(record_pcm16(batch,pcm,input,buffers.wave,frames,channels));
  return record_features(batch,kernels,buffers,shape.samples);
}
Status record_resample_features(ZeBatch& batch,const ResampleFeatureKernels& k,const ResampleFeatureBuffers& b,
                                const FeatureKernels& fk,const FeatureBuffers& fb,uint32_t rate,uint32_t frames,uint32_t channels) {
  ZERO_ASSIGN(s,resample_feature_shape(rate,frames));
  if(rate==16000 || (channels!=1 && channels!=2)) return failure("invalid fixed-rate resampler input",ErrorCode::validation);
  const uint64_t elements=uint64_t(s.blocks)*2048,feature_frames=s.samples/160;
  const std::array<const ZeBuffer*,8> writes{&b.a,&b.b,&fb.wave,&b.peak,&fb.power,&fb.mel,&fb.maximum,&fb.flags};
  const std::array<const ZeBuffer*,10> reads{&b.input,&b.twiddle,&b.finalization,&b.filter,&b.poly,&fb.hann,&fb.filters,&fb.twiddles,&fb.ranges,&fb.taps};
  for(size_t i=0;i<writes.size();++i) {
    for(size_t j=i+1;j<writes.size();++j) if(overlaps(*writes[i],*writes[j]))
      return failure("integrated ASR output buffers overlap",ErrorCode::validation);
    for(size_t j=0;j<reads.size();++j) {
      if(rate==48000 && j==4) continue;
      if(overlaps(*writes[i],*reads[j])) return failure("integrated ASR input and output buffers overlap",ErrorCode::validation);
    }
  }
  if(fb.wave.size()/4<s.samples || fb.hann.size()<400*4 || fb.filters.size()<201*128*4 ||
     fb.twiddles.size()<201*400*2*4 || fb.power.size()/4<feature_frames*201 ||
     fb.mel.size()/4<feature_frames*128 || fb.maximum.size()<4 || fb.ranges.size()<128*2*4 ||
     fb.taps.size()<128*9*4 || fb.flags.size()/4<feature_frames || b.peak.size()<4 ||
     (rate==44100 && b.poly.size()/4<160*12))
    return failure("integrated ASR feature buffers too small",ErrorCode::validation);
  if(b.a.size()/4<elements || b.b.size()/4<elements || b.twiddle.size()/4<uint64_t(s.blocks)*512 ||
     b.finalization.size()/4<1536 || b.filter.size()/4<2048)
    return failure("resampler scratch buffers too small",ErrorCode::validation);
  batch.set_section("asr.resample.forward");
  ZERO_CHECK(record_resample_frame_radf4(batch,k.frame_radf4,b.input,b.b,frames,channels,s.blocks,s.advance,s.preload));
  auto groups=[&](uint32_t n){return uint32_t((uint64_t(s.blocks)*n+63)/64);};
  if(k.forward_three && use_resample_radf4_three(rate,frames)) ZERO_CHECK(batch.add("radf4_three",*k.forward_three,{s.blocks,1,1},{256,1,1},{b.b,b.twiddle,b.a,ZeArg::u32(s.blocks)}));
  else {
  ZERO_CHECK(batch.add("radf4_2",k.forward_radf4,{groups(384),1,1},{64,1,1},{b.b,b.twiddle,b.a,ZeArg::u32(s.blocks),ZeArg::u32(2)}));
  ZERO_CHECK(batch.add("radf4_3",k.forward_radf4,{groups(288),1,1},{64,1,1},{b.a,b.twiddle,b.b,ZeArg::u32(s.blocks),ZeArg::u32(3)}));
  ZERO_CHECK(batch.add("radf4_4",k.forward_radf4,{groups(264),1,1},{64,1,1},{b.b,b.twiddle,b.a,ZeArg::u32(s.blocks),ZeArg::u32(4)}));
  }
  ZERO_CHECK(batch.add("radf2",k.forward_radf2,{groups(516),1,1},{64,1,1},{b.a,b.twiddle,b.b,ZeArg::u32(s.blocks)}));
  ZERO_CHECK(batch.add("finalize",k.finalize,{groups(256),1,1},{64,1,1},{b.b,b.finalization,b.a,ZeArg::u32(s.blocks)}));
  const ZeBuffer* cur=&b.a;const ZeBuffer* next=&b.b;
  batch.set_section("asr.resample.filter and inverse");
  ZERO_CHECK(batch.add("spectrum",k.multiply,{groups(1024),1,1},{64,1,1},{*cur,b.filter,*next,ZeArg::u32(s.blocks)}));std::swap(cur,next);
  ZERO_CHECK(batch.add("preprocess",k.preprocess,{groups(256),1,1},{64,1,1},{*cur,b.finalization,*next,ZeArg::u32(s.blocks)}));std::swap(cur,next);
  ZERO_CHECK(batch.add("radb2",k.inverse_radf2,{groups(516),1,1},{64,1,1},{*cur,b.twiddle,*next,ZeArg::u32(s.blocks)}));std::swap(cur,next);
  for(uint32_t pass=2;pass<=5;++pass) {
    const uint32_t per=pass==2?264:pass==3?288:pass==4?384:512;
    ZERO_CHECK(batch.add("radb4_"+std::to_string(pass),k.inverse_radf4,{groups(per),1,1},{64,1,1},{*cur,b.twiddle,*next,ZeArg::u32(s.blocks),ZeArg::u32(pass)}));std::swap(cur,next);
  }
  batch.set_section("asr.resample.output");
  if(rate==48000) ZERO_CHECK(record_resample_gather_48000(batch,k.gather_or_poly,*cur,fb.wave,s.blocks,frames));
  else ZERO_CHECK(record_resample_poly_full(batch,k.gather_or_poly,*cur,b.poly,fb.wave,s.blocks,frames));
  ZERO_CHECK(record_resample_normalize(batch,k.maximum,k.normalize,fb.wave,b.peak,s.samples));
  return record_features(batch,fk,fb,s.samples);
}
}

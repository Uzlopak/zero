#include "qwen-asr/stem_conv1.hpp"
#include <algorithm>

namespace zero::asr {
std::span<const uint16_t> stem_gelu() {
  static constexpr uint16_t values[]={
#include "qwen-asr/gelu_bits.inc"
  };
  static_assert(std::size(values)==3072);
  return values;
}

Status record_stem_conv1(ZeBatch& batch,const ZeKernel& kernel,const ZeBuffer& mel,
    const ZeBuffer& weight,const ZeBuffer& bias,const ZeBuffer& gelu,const ZeBuffer& output,
    uint32_t frames,uint32_t start,uint32_t width) {
  if (start>=frames || start%100 || !width || width>(std::min(frames,100u)+1)/2 ||
      mel.size()/512<frames || mel.size()>UINT32_MAX || weight.size()<480*9*2 || bias.size()<480*2 ||
      gelu.size()<stem_gelu().size_bytes() || output.size()<width*64*480*2)
    return failure("invalid ASR input convolution dimensions or buffers",ErrorCode::validation);
  return batch.add("asr_stem_input",kernel,{5,64,width},{96,1,1},
      {mel,weight,bias,gelu,output,ZeArg::u32(frames),ZeArg::u32(start)});
}
}

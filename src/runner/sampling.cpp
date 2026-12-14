#include "runner/sampling.hpp"
#include "cli/model_sampler.hpp"

namespace zero {
Status qwen4_record_sample(ZeBatch& batch,const ZeKernel& kernel,const Qwen4SampleBuffers& b,uint32_t vocab,
                            bool nucleus,const ZeKernel* mass,const ZeKernel* pick) {
  const uint32_t chunks=vocab?(vocab-1)/kSampleChunk+1:0;
  if (!vocab || b.logits.size()<size_t(vocab)*4 || b.state.size()<9*4 || b.params.size()<sizeof(SampleParams) ||
      b.token.size()<4 || b.partial.size()<size_t(chunks)*kSampleBins*4)
    return failure("Qwen4: incomplete sampling buffers");
  const auto pass=[&](uint32_t mode,uint32_t groups) {
    const ZeKernel& selected=mode==3 && mass?*mass:mode==5 && pick?*pick:kernel;
    const char* name=mode==3 && mass?"sample_mass":mode==5 && pick?"sample_pick":"sample";
    return batch.add(name,selected,{groups,1,1},{128,1,1},
        {b.logits,b.state,b.partial,b.params,b.token,ZeArg::u32(vocab),ZeArg::u32(mode)});
  };
  ZERO_CHECK(pass(0,1));
  if(nucleus)
    for(int round=0;round<6;++round){ZERO_CHECK(pass(1,chunks));ZERO_CHECK(pass(2,1));}
  ZERO_CHECK(pass(3,chunks));ZERO_CHECK(pass(4,1));
  return pass(5,1);
}
}

#include "runner/sampling.hpp"
#include "runner/model_sampler.hpp"

namespace zero {
Status qwen4_record_sample(ZeBatch& batch,const ZeKernel& kernel,const Qwen4SampleBuffers& b,uint32_t vocab,
                            bool nucleus,const ZeKernel* mass,const ZeKernel* pick,uint32_t rows) {
  const uint32_t chunks=vocab?(vocab-1)/kSampleChunk+1:0;
  if (!vocab || !rows || rows>8 || (rows>1 && (mass || pick)) ||
      b.logits.size()<size_t(rows)*vocab*4 || b.state.size()<(rows==1?9*4:size_t(rows)*64) ||
      b.params.size()<rows*sizeof(SampleParams) || b.token.size()<(rows==1?4:size_t(rows)*16) ||
      b.partial.size()<size_t(rows)*chunks*kSampleBins*4)
    return failure("Qwen4: incomplete sampling buffers");
  const auto pass=[&](uint32_t mode,uint32_t groups) {
    const ZeKernel& selected=mode==3 && mass?*mass:mode==5 && pick?*pick:kernel;
    const char* name=mode==3 && mass?"sample_mass":mode==5 && pick?"sample_pick":"sample";
    return batch.add(name,selected,{groups,rows,1},{128,1,1},
        {b.logits,b.state,b.partial,b.params,b.token,ZeArg::u32(vocab),ZeArg::u32(mode)});
  };
  ZERO_CHECK(pass(0,1));
  if(nucleus)
    for(int round=0;round<6;++round){ZERO_CHECK(pass(1,chunks));ZERO_CHECK(pass(2,1));}
  ZERO_CHECK(pass(3,chunks));ZERO_CHECK(pass(4,1));
  return pass(5,1);
}
}

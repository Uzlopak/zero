#include "mtp_kernels.hpp"
namespace zero {
Status mtp_markov_state(KernelBatch& batch,const MtpMarkovState& b,MtpMarkovShape s,uint32_t step) {
  const uint64_t rank=s.rank;
  if (!step || step>=8 || !rank || rank%4 || rank>UINT64_MAX/6/rank || !s.vocab ||
      !s.visible || s.visible>s.vocab ||
      b.context.size()/4<(uint64_t(step)+1)*3*rank || b.sparse.size()/4<6*rank*rank ||
      b.bias.size()/4<3*rank || b.embedding.size()/2<uint64_t(s.vocab)*rank ||
      b.state_in.size()/4<rank || b.state_out.size()/4<rank || b.latent.size()/4<rank ||
      b.drafts.size()/4<step || b.params.size()<16)
    return failure("invalid draft Markov recurrence");
  return batch.add("mtp markov state","mtp_markov",{step,s.rank,s.vocab,s.visible,0},
      {(s.rank+127)/128,1,1},{{0,b.context},{1,b.sparse},{2,b.bias},{3,b.embedding},
       {4,b.state_in},{5,b.state_out,true},{6,b.latent,true},{7,b.drafts},{10,b.params}});
}
}

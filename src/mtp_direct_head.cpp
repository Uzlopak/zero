#include "mtp_direct_head.hpp"
namespace zero {
Status mtp_direct_input(KernelBatch& batch,const Buffer& hidden,const Buffer& correction,
                        const Buffer& out,uint32_t step,uint32_t width) {
  if (!step || step>=8 || !width || hidden.size()/4<(uint64_t(step)+1)*width ||
      correction.size()/4<width || out.size()/4<width)
    return failure("invalid unfolded Markov input");
  return batch.add("mtp direct input","mtp_direct_head",{step,width,1,1,0},
      {(width+127)/128,1,1},{{0,hidden},{1,correction},{2,out,true}});
}
Status mtp_direct_pick(KernelBatch& batch,const Buffer& partials,const Buffer& drafts,
                       uint32_t step,uint32_t count) {
  if (!step || step>=8 || !count || partials.size()/8<count || drafts.size()/4<step)
    return failure("invalid unfolded Markov selection");
  return batch.add("mtp direct pick","mtp_direct_head",{step,1,count,1,1},{1,1,1},
      {{3,partials},{4,drafts,true}});
}
Result<Buffer> mtp_head_confidence(VkDeviceContext& ctx,KernelBatch& batch,const Buffer& logits,
    const Buffer& drafts,const Buffer& confidence,uint32_t step,uint32_t visible) {
  if (!step || step>=8 || !visible || visible>1048576 || logits.size()/4<visible ||
      drafts.size()/4<step || confidence.size()/4<step)
    return failure("invalid Markov confidence buffers");
  const uint32_t count=(visible+511)/512;
  ZERO_ASSIGN(scratch,kernel_buffer(ctx,size_t(count)*sizeof(float)));
  ZERO_CHECK(batch.add("mtp confidence partials","mtp_head_confidence",{step,visible,1,1,0},
      {count,1,1},{{0,logits},{1,drafts},{2,scratch,true}}));
  ZERO_CHECK(batch.add("mtp confidence sum","mtp_head_confidence",{step,visible,1,1,1},
      {1,1,1},{{2,scratch},{3,confidence,true}}));
  return scratch;
}
}

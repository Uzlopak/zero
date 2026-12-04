#include "q2_head_select.hpp"
namespace zero {
Result<std::vector<Buffer>> record_q2_head_shortlist(VkDeviceContext& ctx,KernelBatch& batch,
    const Buffer& coarse,uint32_t visible,const Buffer& selected) {
  if (!visible || visible>1048576 || coarse.size()/4<visible || selected.size()<64*8 ||
      coarse.handle()==selected.handle()) return failure("invalid Q2 shortlist buffers");
  std::vector<Buffer> scratch;
  scratch.reserve(4);
  const Buffer* input=&coarse;
  uint32_t width=visible,mode=1;
  while (true) {
    const uint32_t groups=(width+1023)/1024;
    const Buffer* output=&selected;
    if (groups>1) {
      ZERO_ASSIGN(value,kernel_buffer(ctx,size_t(groups)*64*8));
      scratch.push_back(std::move(value)); output=&scratch.back();
    }
    ZERO_CHECK(batch.add("draft top64","q2_head_select",{mode,width,1,1,0},{groups,1,1},
        {{0,coarse},{1,*input},{2,*output,true}}));
    if (groups==1) break;
    input=output; width=groups*64; mode=2;
  }
  return scratch;
}
Status record_q8_head_rescore(KernelBatch& batch,ModelMatrix head,const Buffer& input,
    const Buffer& selected,const Buffer& cap,const Buffer& logits,const Buffer& partials,uint32_t visible) {
  if (head.type!=GgufType::Q8_0 || !head.k || head.k%32 || head.k>4096 || !head.n ||
      !visible || visible>head.n || !head.payload || !head.scales ||
      uint64_t(head.k)*head.n>UINT32_MAX || head.payload->size()<uint64_t(head.k)*head.n ||
      head.scales->size()/4<(uint64_t(head.k)*head.n/32+1)/2 || input.size()/4<head.k ||
      selected.size()<64*8 || cap.size()<4 || logits.size()/4<head.n || partials.size()<64*8)
    return failure("invalid Q8 shortlist rescore buffers");
  if (logits.handle()==partials.handle()) return failure("Q8 rescore outputs alias");
  for (const Buffer* source:{head.payload,head.scales,&input,&selected,&cap})
    if (source->handle()==logits.handle() || source->handle()==partials.handle())
      return failure("Q8 rescore output aliases an input");
  ZERO_CHECK(batch.add("draft mask q support","q8_head_rescore",{1,head.k,head.n,visible,0},
      {(head.n+127)/128,1,1},{{4,logits,true}}));
  return batch.add("draft Q8 rescore64","q8_head_rescore",{1,head.k,head.n,visible,1},
      {64,1,1},{{0,input},{1,*head.payload},{2,*head.scales},{3,selected},{4,logits,true},{5,cap},{6,partials,true}});
}
}

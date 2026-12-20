#include "qwen-vl/attention_interleaved.hpp"
#include <functional>
#include <cmath>
namespace zero::vl {
namespace {
bool overlap(const ZeBuffer& a,const ZeBuffer& b) {
  const auto* ap=a.data<uint8_t>(); const auto* bp=b.data<uint8_t>(); const std::less<const uint8_t*> before;
  return before(ap,bp+b.size()) && before(bp,ap+a.size());
}
}
Status record_attention_interleaved(ZeContext& ctx,ZeBatch& batch,const ZeKernel& pack,const ZeKernel& attention,
    VisionGrid grid,const ZeBuffer& qkv,const ZeBuffer& workspace,const ZeBuffer& output) {
  const uint64_t cells=uint64_t(grid.width)*grid.height;
  if(!cells || cells>1024) return failure("invalid attention grid",ErrorCode::validation);
  const uint64_t rows=cells*4, bytes=rows*1152*4;
  if(rows<32) {
    if(qkv.allocation_context()!=ctx.context() || output.allocation_context()!=ctx.context() ||
       uintptr_t(qkv.mapped())%4 || uintptr_t(output.mapped())%4 || qkv.size()<bytes*3 || output.size()<bytes ||
       overlap(qkv,output)) return failure("invalid attention buffers");
    if(attention.info().name!="vl_attention_small_slm") return failure("small grid needs the small attention kernel");
    return batch.add("vl_attention_small_slm",attention,{1,16,1},{128,1,1},
                     {qkv,output,ZeArg::u32(uint32_t(rows))});
  }
  const uint64_t kwords=16*((rows+127)/128)*16*320, vwords=16*((rows+127)/128)*8*576;
  for(const ZeBuffer* b:{&qkv,&workspace,&output})
    if(b->allocation_context()!=ctx.context() || uintptr_t(b->mapped())%4) return failure("invalid attention buffer");
  const bool direct=attention.info().name=="vl_attention_packed_out";
  const bool rotate=pack.info().name=="vl_rope_interleave";
  if(qkv.size()<bytes*3 || workspace.size()<(kwords+vwords)*4 || output.size()<(direct?bytes/2:bytes) ||
     overlap(qkv,workspace) || overlap(qkv,output) || overlap(workspace,output)) return failure("invalid attention buffers");
  if((!rotate && pack.info().name!="vl_attention_interleave_nr") ||
     (!direct && attention.info().name!="vl_attention_interleaved_nr128" && attention.info().name!="vl_attention_interleaved_qslm"))
    return failure("unexpected attention kernel");
  if(rotate) {
    ZERO_CHECK(batch.add(pack.info().name,pack,{uint32_t((kwords+vwords)/128),1,1},{128,1,1},
      {qkv,workspace,ZeArg::u32(uint32_t(rows)),ZeArg::u32(uint32_t(kwords)),
       ZeArg::u32(grid.width),ZeArg::f32(std::pow(10000.0f,-2.0f/36.0f))}));
  } else ZERO_CHECK(batch.add("vl_attention_interleave_nr",pack,{uint32_t((kwords+vwords+127)/128),1,1},{128,1,1},
                       {qkv,workspace,ZeArg::u32(uint32_t(rows)),ZeArg::u32(uint32_t(kwords))}));
  return batch.add(attention.info().name,attention,{uint32_t((rows+31)/32),16,1},{128,1,1},
                   {qkv,workspace,output,ZeArg::u32(uint32_t(rows)),ZeArg::u32(uint32_t(kwords)),ZeArg::f32(8.484375f)});
}
}

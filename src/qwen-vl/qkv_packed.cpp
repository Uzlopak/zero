#include "qwen-vl/qkv_packed.hpp"
#include <array>
#include <functional>
namespace zero::vl {
namespace {
bool overlap(const ZeBuffer& a,const ZeBuffer& b) {
  const auto* ap=a.data<uint8_t>(); const auto* bp=b.data<uint8_t>(); const std::less<const uint8_t*> before;
  return before(ap,bp+b.size()) && before(bp,ap+a.size());
}
}
Status record_qkv_from_packed(ZeContext& ctx,ZeBatch& batch,const ZeKernel& kernel,VisionGrid grid,
  const ZeBuffer& workspace,const ZeBuffer& weight,const ZeBuffer& bias,const ZeBuffer& output) {
  const uint64_t cells=uint64_t(grid.width)*grid.height;
  if(!cells || cells>1024) return failure("invalid QKV grid",ErrorCode::validation);
  const uint64_t rows=cells*4;
  for(const ZeBuffer* b:{&workspace,&weight,&bias,&output}) if(b->allocation_context()!=ctx.context()) return failure("QKV context mismatch");
  if(workspace.size()<rows*1152*2 || weight.size()<uint64_t(3456)*1152*2 || bias.size()<3456*4 || output.size()<rows*3456*4 ||
     uintptr_t(workspace.mapped())%4 || uintptr_t(weight.mapped())%4 || uintptr_t(bias.mapped())%4 || uintptr_t(output.mapped())%4 ||
     overlap(workspace,output) || overlap(weight,output) || overlap(bias,output)) return failure("invalid QKV buffers");
  const bool tile64=kernel.info().name=="vl_qkv_packed64_slm";
  if(!tile64 && kernel.info().name!="vl_qkv_packed") return failure("unexpected QKV kernel");
  // The 64-row kernel takes rows first inside passes of 32 blocks of 64 rows, so that a pass's input stays in the L2:
  // its groups are {block in the pass, chunk of 128 channels, pass}. vl_qkv_packed takes {chunk, block of 32 rows}.
  const std::array<uint32_t,3> groups=tile64?std::array<uint32_t,3>{32,27,uint32_t(((rows+63)/64+31)/32)}
                                            :std::array<uint32_t,3>{27,uint32_t((rows+31)/32),1};
  return batch.add(kernel.info().name,kernel,groups,{128,1,1},{workspace,weight,bias,output,ZeArg::u32(uint32_t(rows))});
}
Status record_qkv_packed(ZeContext& ctx,ZeBatch& batch,const ZeKernel& pack,const ZeKernel& kernel,VisionGrid grid,
  const ZeBuffer& input,const ZeBuffer& weight,const ZeBuffer& bias,const ZeBuffer& workspace,const ZeBuffer& output) {
  const uint64_t cells=uint64_t(grid.width)*grid.height;
  if(!cells || cells>1024) return failure("invalid QKV grid",ErrorCode::validation);
  const uint64_t rows=cells*4;
  for(const ZeBuffer* b:{&input,&weight,&bias,&workspace,&output}) if(b->allocation_context()!=ctx.context()) return failure("QKV context mismatch");
  if(input.size()<rows*1152*4 || workspace.size()<rows*1152*2 || weight.size()<uint64_t(3456)*1152*2 || bias.size()<3456*4 || output.size()<rows*3456*4 ||
    uintptr_t(input.mapped())%4 || uintptr_t(weight.mapped())%4 || uintptr_t(bias.mapped())%4 || uintptr_t(workspace.mapped())%4 || uintptr_t(output.mapped())%4 ||
    overlap(input,workspace) || overlap(weight,workspace) || overlap(bias,workspace) || overlap(output,workspace) || overlap(input,output) || overlap(weight,output) || overlap(bias,output)) return failure("invalid QKV buffers");
  if(pack.info().name!="vl_qkv_pack") return failure("unexpected QKV pack kernel");
  const auto& name=kernel.info().name;
  if(name!="vl_qkv_packed" && name!="vl_qkv_packed64_slm") return failure("unexpected QKV kernel");
  ZERO_CHECK(batch.add("vl_qkv_pack",pack,{uint32_t((rows*576+127)/128),1,1},{128,1,1},{input,workspace,ZeArg::u32(uint32_t(rows*576))}));
  return record_qkv_from_packed(ctx,batch,kernel,grid,workspace,weight,bias,output);
}
}

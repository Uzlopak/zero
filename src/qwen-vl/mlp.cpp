#include "qwen-vl/mlp.hpp"
#include "qwen-vl/layer_norm_pack.hpp"
#include <array>
#include <functional>
namespace zero::vl {
Status record_mlp(ZeContext& ctx,ZeBatch& batch,VisionGrid grid,MlpKernels k,MlpWeights w,
                  const ZeBuffer& residual,const ZeBuffer& a,const ZeBuffer& b,const ZeBuffer& output) {
  const uint64_t cells=uint64_t(grid.width)*grid.height;
  if(!cells || cells>1024) return failure("invalid MLP grid",ErrorCode::validation);
  const uint64_t rows=cells*4;
  const bool fused=k.up.info().name=="vl_mlp_up_fused";
  const std::array<const ZeBuffer*,10> buffers{&residual,&a,&b,&output,&w.norm_scale,&w.norm_bias,&w.up,&w.up_bias,&w.down,&w.down_bias};
  const std::array<uint64_t,10> sizes{rows*1152*4,rows*4304*(fused?2:4),rows*(fused?1152:4304)*2,rows*1152*4,1152*4,1152*4,
                                      uint64_t(1152)*4304*2,4304*4,uint64_t(4304)*1152*2,1152*4};
  for(size_t i=0;i<buffers.size();++i)
    if(buffers[i]->allocation_context()!=ctx.context() || uintptr_t(buffers[i]->mapped())%4 || buffers[i]->size()<sizes[i])
      return failure("invalid MLP buffer",ErrorCode::validation);
  const std::less<const uint8_t*> before;
  for(size_t i=0;i<4;++i) for(size_t j=i+1;j<buffers.size();++j) {
    auto* x=buffers[i]->data<uint8_t>(); auto* y=buffers[j]->data<uint8_t>();
    if(before(x,y+sizes[j]) && before(y,x+sizes[i])) return failure("overlapping MLP buffers",ErrorCode::validation);
  }
  if((!fused && k.up.info().name!="vl_mlp_up") ||
     (!fused && (!k.gelu_pack || k.gelu_pack->get().info().name!="vl_mlp_gelu_pack")) || k.down.info().name!="vl_mlp_down")
    return failure("unexpected MLP kernel",ErrorCode::validation);
  ZERO_CHECK(record_layer_norm_pack(ctx,batch,k.norm_pack,grid,residual,w.norm_scale,w.norm_bias,b));
  // The fused up projection takes rows first inside passes of 32 blocks of 64 rows, so that a pass's input stays in the L2:
  // its groups are {block in the pass, chunk of 128 channels, pass}. vl_mlp_up takes {chunk, block}.
  const uint32_t blocks=uint32_t((rows+63)/64);
  const std::array<uint32_t,3> up=fused?std::array<uint32_t,3>{32,34,(blocks+31)/32}:std::array<uint32_t,3>{34,blocks,1};
  ZERO_CHECK(batch.add(k.up.info().name,k.up,up,{128,1,1},{b,w.up,w.up_bias,a,ZeArg::u32(uint32_t(rows))}));
  if(!fused) {
    const uint32_t words=uint32_t(rows*2152);
    ZERO_CHECK(batch.add("vl_mlp_gelu_pack",k.gelu_pack->get(),{(words+255)/256,1,1},{256,1,1},{a,b,ZeArg::u32(words)}));
  }
  return batch.add("vl_mlp_down",k.down,{9,uint32_t((rows+63)/64),1},{128,1,1},{fused?a:b,w.down,w.down_bias,residual,output,ZeArg::u32(uint32_t(rows))});
}
}

#include "qwen-vl/tower.hpp"
#include <algorithm>
namespace zero::vl {
Result<TowerPlan> plan_tower(VisionGrid grid,bool fused_mlp) {
  const uint64_t cells=uint64_t(grid.width)*grid.height;
  if(!cells || cells>1024) return failure("invalid tower grid",ErrorCode::validation);
  const uint64_t rows=cells*4, row=rows*1152*4, qkv=rows*3456*4, f32=rows*4304*4, f16=rows*4304*2;
  const uint64_t attention=rows<32?0:((rows+127)/128)*622592;
  const uint64_t shared_f32=std::max(qkv,fused_mlp?rows*4304*2:f32);
  const uint64_t shared_f16=std::max(fused_mlp?rows*1152*2:f16,attention);
  return TowerPlan{grid,uint32_t(rows),row,row,qkv,f32,f16,attention,shared_f32,shared_f16,4*row+shared_f32+shared_f16};
}
}

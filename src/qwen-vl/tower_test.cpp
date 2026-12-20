#include "qwen-vl/tower.hpp"
#include "core/test_support.hpp"
#include <limits>
using namespace zero;
using namespace zero::vl;
int main() {
  auto small=test_value(plan_tower({1,1}));
  test_require(small.rows==4 && small.input_bytes==4*1152*4 && small.residual_bytes==4*1152*4,"small rows");
  test_require(small.qkv_bytes==4*3456*4 && small.mlp_f32_bytes==4*4304*4 && small.mlp_f16_bytes==4*4304*2,"scratch sizes");
  test_require(small.attention_bytes==0 && small.shared_f16_bytes==small.mlp_f16_bytes,"small attention needs no workspace");
  test_require(small.total_bytes==4*(4*1152*4+4304*4+4304*2),"shared scratch accounting");
  auto below=test_value(plan_tower({7,1},true)), boundary=test_value(plan_tower({8,1},true));
  test_require(below.attention_bytes==0 && below.shared_f16_bytes==28*1152*2,"small-grid fused workspace");
  test_require(boundary.attention_bytes==622592 && boundary.shared_f16_bytes==622592,"large-grid boundary workspace");
  auto a=test_value(plan_tower({20,15})),b=test_value(plan_tower({15,20}));
  test_require(a.rows==1200 && a.total_bytes==b.total_bytes,"equal-area transposed workspace");
  test_require(a.shared_f16_bytes==a.mlp_f16_bytes && a.attention_bytes<=a.shared_f16_bytes,"shared packed workspace");
  auto fused=test_value(plan_tower({20,15},true));
  test_require(fused.shared_f32_bytes==fused.qkv_bytes && fused.shared_f16_bytes==fused.attention_bytes,"fused scratch reuse");
  test_require(fused.total_bytes==4*fused.input_bytes+fused.shared_f32_bytes+fused.shared_f16_bytes,"fused retained bytes");
  auto direct=test_value(plan_tower({20,15},true,true));
  test_require(direct.total_bytes+1200*1152*2==fused.total_bytes,"direct packed attention halves output storage");
  auto mixed=test_value(plan_tower({8,1},true,true));
  test_require(mixed.total_bytes==boundary.total_bytes-4*1152*4,"retain room for the 28-row FP32 fallback");
  test_require(fused.total_bytes<a.total_bytes,"fused scratch is smaller");
  test_require(a.grid.width!=b.grid.width && a.grid.height!=b.grid.height,"recording key retains both axes");
  auto maximum=test_value(plan_tower({32,32}));
  test_require(maximum.rows==4096 && maximum.total_bytes==uint64_t(4096)*(4*1152*4+4304*4+4304*2),"maximum workspace");
  test_require(!plan_tower({0,1}) && !plan_tower({1,0}) && !plan_tower({33,32}) &&
               !plan_tower({std::numeric_limits<uint32_t>::max(),std::numeric_limits<uint32_t>::max()}),"invalid grid");
}

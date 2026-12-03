#include "test_support.hpp"
#include "vk_pipeline.hpp"
#include "specialization_ids.hpp"
#include <iostream>

using namespace zero;
int main() {
  auto ctx = test_value(VkDeviceContext::create());
  struct Case { const char* shader; PipelineSpec spec; uint32_t grf, slm; };
  const Case cases[] = {
      {"block_ops", {1,2304,1,1,0,true,16}, 14,32},
      {"lm_head_q8", {1,2304,201024,1,INKLING_Q8_HEAD_EPILOGUE,true,16}, 41,64},
      {"lm_head_q8_decode", {1,2304,201024,1,INKLING_Q8_HEAD_EPILOGUE,true,16}, 48,10500},
      {"fused_gqa_decode", {1,128,24,8,1,true,16}, 63,6144},
      {"dense_proj", {1,3072,2304,1,8,true,16}, 41,0},
      {"fused_attention_proj", {1,2304,3072,1024,293128,true,16}, 43,4},
      {"fused_attention_proj_decode", {1,2304,3072,1024,0,true,16}, 24,0},
      {"fused_attention_boundary", {1,2304,4,5,3,true,16}, 41,46348},
      {"loop_gate_decode", {1,2304,64,4,0,true,16}, 28,64},
      {"loop_gate_decode", {1,2304,64,1,1,true,16}, 28,64},
      {"loop_gate_decode", {1,2304,64,4,INKLING_LOOP_GATE_RMS,true,16}, 12,64},
      {"loop_gate_decode", {1,2304,64,1,1u|INKLING_LOOP_GATE_RMS,true,16}, 12,64},
      {"fused_depth_pair", {1,2304,2,2,1,true,16}, 38,88},
      {"fused_depth_pair", {1,2304,3,2,1,true,16}, 38,132},
      {"fused_depth_pair", {1,2304,4,2,1,true,16}, 38,176},
      {"loop_down_qkv", {1,2304,64,1,0,true,10}, 41,0},
      {"loop_down_bf16", {1,2304,64,4,1,true,10}, 32,0},
      {"loop_down_bf16", {1,2304,64,1,7u|INKLING_LOOP_DOWN_QKV,true,10}, 32,0},
      {"loop_down_grouped", {1,2304,64,4,0,true,8}, 43,0},
      {"fused_depth", {1,2304,1,5,256,true,16}, 38,9468},
      {"inkling_greedy", {1,201024,200058,25008,INKLING_GREEDY_HEAD_MERGE,true,16}, 12,128},
      {"inkling_router_bf16", {1,2304,1152,128,1,true,16}, 32,0},
      {"inkling_route_top8", {1,2304,1152,128,1,true,16}, 40,1024},
      {"fused_moe_route_parallel", {1,2304,1152,128,1,true,16}, 40,1028},
      {"embedding_norm", {1,2304,201024,1,0,true,16}, 19,9248},
      {"inkling_moe_gate", {1,2304,1152,128,INKLING_MOE_PACKED,true,16}, 28,512},
      {"inkling_moe_gate_decode", {1,2304,1152,128,INKLING_MOE_PACKED,true,16}, 24,512},
      {"inkling_moe_down_decode", {1,2304,1152,4u|(259u<<INKLING_DOWN_EPILOGUE_SHIFT),INKLING_MOE_PACKED,true,16}, 32,1024},
      {"inkling_moe_gate_decode", {1,2304,1152,128,INKLING_MOE_PACKED|INKLING_MOE_Q8_FORMAT,true,16}, 32,512},
      {"inkling_moe_down_decode", {1,2304,1152,4u|(259u<<INKLING_DOWN_EPILOGUE_SHIFT),INKLING_MOE_PACKED|INKLING_MOE_Q8_FORMAT,true,16}, 36,1024},
      {"inkling_moe_down", {1,2304,1152,128,INKLING_MOE_PACKED,true,16}, 28,256},
      {"inkling_moe_gate_virtual16", {1,2304,1152,128,INKLING_MOE_PACKED|INKLING_MOE_Q8_FORMAT,true,16}, 38,0},
      {"inkling_moe_down_output", {1,2304,1152,4u|(259u<<INKLING_DOWN_EPILOGUE_SHIFT),INKLING_MOE_PACKED,true,16}, 60,5184},
      {"inkling_moe_down_output_virtual16", {1,2304,1152,4u|(259u<<INKLING_DOWN_EPILOGUE_SHIFT),INKLING_MOE_PACKED|INKLING_MOE_Q8_FORMAT,true,16}, 35,0},
  };
  bool passed = true;
  for (const auto& c : cases) {
    auto pipeline = test_value(ComputePipeline::create(ctx,std::string("build/")+c.shader+".spv",c.spec));
    const auto d = test_value(pipeline.diagnostics(false));
    const uint32_t simd = std::string_view(c.shader).ends_with("_virtual16") ||
        std::string_view(c.shader)=="lm_head_q8_decode" || std::string_view(c.shader)=="loop_gate_decode" || std::string_view(c.shader)=="fused_attention_proj_decode" ||
        std::string_view(c.shader)=="inkling_moe_gate" || std::string_view(c.shader)=="inkling_moe_down" ||
        std::string_view(c.shader)=="inkling_moe_down_decode" || std::string_view(c.shader)=="inkling_moe_gate_decode" || std::string_view(c.shader)=="inkling_greedy" ||
        std::string_view(c.shader)=="inkling_router_bf16" || std::string_view(c.shader)=="inkling_route_top8" ||
        std::string_view(c.shader).starts_with("loop_down") ? 8u : 16u;
    const bool good = d.register_spill_stats && d.workgroup_memory_stats && d.subgroup_size == simd &&
        d.registers && d.registers <= c.grf && d.slm_bytes <= c.slm && !d.spills && !d.fills;
    std::cout << c.shader << " format=" << c.spec.weight_format << " GRF=" << d.registers
              << " SLM=" << d.slm_bytes << " spills=" << d.spills << " fills=" << d.fills
              << " passed=" << good << '\n';
    passed = passed && good;
  }
  test_require(passed,"decode kernels exceed reduced resource budgets");
}

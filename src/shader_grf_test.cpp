#include "test_support.hpp"
#include "vk_pipeline.hpp"
#include "vk_subgroup.hpp"
#include "specialization_ids.hpp"
#include <iostream>

using namespace zero;

int main() {
  auto ctx = test_value(VkDeviceContext::create());
  const auto check = [&](const char* shader, PipelineSpec spec, uint32_t limit, uint32_t slm) {
    auto pipeline = test_value(ComputePipeline::create(ctx, std::string("build/") + shader + ".spv", spec));
    const auto d = test_value(pipeline.diagnostics(false));
    std::cout << shader << " M=" << spec.batch_m << " OP=" << spec.weight_format
              << " SIMD=" << d.subgroup_size << " GRF=" << d.registers
              << " spills=" << d.spills << " fills=" << d.fills << " SLM=" << d.slm_bytes << std::endl;
    test_require(d.register_spill_stats && d.subgroup_size == kernel_subgroup_size(shader,spec.weight_format) && d.registers &&
                 d.registers <= limit && !d.spills && !d.fills,
                 std::string(shader) + " exceeds the reduced live-GRF budget or spills/fills");
    test_require(d.workgroup_memory_stats && d.slm_bytes <= slm,
                 std::string(shader) + " exceeds the SLM budget");
  };
  // Production widths, both loop branches and every supported graph capacity.
  // These are compiler-resource checks; functional tests independently check results.
  for (uint32_t m : {1u,4u,8u,64u,128u,256u,512u,768u,1024u}) {
    check("fused_qkv_post", {m,128,24,8,16,false,14}, m == 1 ? 55 : 45, 64);
    check("fused_loop_norm", {m,2304,64,1,0,false,14}, 34, 9248);
    check("fused_loop_norm", {m,2304,64,1,1,false,14}, 34, 9248);
    check("dense_proj", {m,13824,2304,1,8,false,8}, 41, 0);
    check("dense_proj", {m,3072,2304,1,8,false,8}, 41, 0);
    check("dense_proj", {m,2304,3072,1024,INKLING_DENSE_Q8_QKV,false,8}, 45, 0);
    check("dense_proj", {m,2304,32,1,0,false,8}, 33, 0);
  }
}

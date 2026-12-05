#include "vk_subgroup.hpp"
#include "specialization_ids.hpp"
#include "test_support.hpp"
#include <array>
#include <iostream>

namespace zero {
bool run_vk_subgroup_tests() {
  const ComputeSubgroupSupport supported{32,8,32,128,VK_SHADER_STAGE_COMPUTE_BIT,
      VK_SHADER_STAGE_COMPUTE_BIT,true,true};
  test_ok(require_kernel_subgroup(supported,16,true));
  test_ok(require_kernel_subgroup(supported,8,true));
  test_ok(require_kernel_subgroup(supported,32,true));
  test_require(kernel_subgroup_size("q2_head_score")==Q2_HEAD_SCORE_SUBGROUP,
      "Q2 score lane mapping requires its explicit logical subgroup size");
  for (auto module:{"q2_head_select","q8_head_rescore","mtp_head_confidence"})
    test_require(kernel_subgroup_size(module)==16,"draft head subgroup selection changed");
  test_require(kernel_subgroup_size("inkling_moe_gate_decode16")==16 &&
      kernel_subgroup_size("inkling_moe_gate_decode")==8,"gate widths must be selected independently");
  for (auto module : {"embedding_norm_bf16", "lm_head_bf16"})
    test_require(kernel_subgroup_size(module)==8,"BF16 model kernels require physical SIMD8");
  test_require(kernel_subgroup_size("fused_attention_proj",INKLING_ATTENTION_SIMD8)==8,
      "ported prefill projection must request SIMD8");
  test_require(kernel_subgroup_size("fused_attention_proj",0)==16 &&
      kernel_subgroup_size("fused_attention_proj")==16,"decode projection must retain logical subgroup16");
  for (auto module : {"dense_proj", "fused_depth", "fused_depth_pair", "fused_depth_prefill", "fused_depth_pair_prefill"})
    test_require(kernel_subgroup_size(module)==16,"low-register kernels must retain logical subgroup16");
  for (auto module : {"dense_prefill", "dense_prefill_simd", "dense_prefill_fallback"})
    test_require(kernel_subgroup_size(module)==16,"scalar dense prefill must retain logical subgroup16");
  for (auto module : {"fused_attention_boundary","fused_attention_boundary_prefill","fused_qkv_post",
                      "embedding_norm","inkling_sample"})
    test_require(kernel_subgroup_size(module)==8,std::string(module)+" must use physical SIMD8");
  for (auto rows : {"2", "4", "8"}) for (auto projection : {"gate", "down"})
    for (auto format : {"_pack", "_q8_pack"})
      test_require(kernel_subgroup_size("inkling_moe_prefill"+std::string(rows)+"_"+projection+format)==8,
          "packed MoE prefill must use SIMD8 for every job size and weight format");
  for (auto module : {"inkling_moe_pack", "build/inkling_greedy.spv",
                      "/tmp/build/inkling_moe_prefill8_gate_pack.spv", "mtp_dense",
                      "inkling_moe_prefill2_gate_pack", "inkling_moe_prefill2_down_q8_pack",
                      "q4k_decode_test", "nvfp4_decode_test", "xmx_nvfp4_test"})
    test_require(kernel_subgroup_size(module)==8,"ported shader did not select SIMD8");
  test_require(kernel_subgroup_size("dense_prefill_xmx")==8 && kernel_subgroup_size("dense_input_pack")==8,
      "dense cooperative prefill and input packing require SIMD8");
  test_require(kernel_subgroup_size("xmx_decode_inactive_rows")==8,
      "inactive-row matrix probe must use its explicit SIMD8 fragment mapping");
  test_require(kernel_subgroup_size("q8_int8_head")==8,"integer Q8 head requires its checked SIMD8 mapping");
  for (auto module : {"inkling_moe_gate_virtual16","inkling_moe_down_output_virtual16"})
    test_require(kernel_subgroup_size(module)==8,"virtual SIMD16 decode must use physical SIMD8");
  test_require(kernel_subgroup_size("loop_down_qkv_grouped")==8,
      "grouped QKV diagnostic must use physical SIMD8");
  test_require(kernel_subgroup_size("fused_gqa_decode")==8,
      "fused decode GQA must request physical SIMD8");
  for (auto module : {"fused_loop_norm", "inkling_moe_down_output", "mtp_attention",
                      "boundary_loop_down", "depth_loop_down"})
    test_require(kernel_subgroup_size(module)==8,"Mesa regression kernels require physical SIMD8");
  test_require(kernel_subgroup_size("qwen35_attn")==8,"grouped Qwen3.5 attention needs SIMD8 registers");
  for (auto module : {"loop_down", "loop_down_grouped", "loop_down_qkv"})
    test_require(kernel_subgroup_size(module)==8,"loop down path must use physical SIMD8");
  for (auto module : {"moe_gate_up","moe_down","moe_route","moe_route_finalize",
                      "moe_megakernel","moe_xmx_megakernel_fp16","mtp_qk"})
    test_require(kernel_subgroup_size(module)==8,"ported legacy diagnostic requires physical SIMD8");
  for (auto module : {"unknown.spv"})
    test_require(kernel_subgroup_size(module)==16,"unported shader lost its width contract");
  for (uint32_t mode : {2u,3u,4u,6u,7u,10u,11u})
    test_require(kernel_subgroup_size("block_ops",mode)==8,"elementwise mode requires SIMD8");
  for (uint32_t mode : {0u,1u,5u,8u,9u})
    test_require(kernel_subgroup_size("block_ops",mode)==8,"block normalization must use SIMD8");
  for (uint32_t mode : {0u,1u,2u,3u,4u,5u,6u})
    test_require(kernel_subgroup_size("mtp_ops",mode)==8u,"DSpark mode width mismatch");
  auto caps=supported;
  // A default of 32 does not imply that an explicit size 16 is supported.
  caps.min_size=32;
  test_require(!require_kernel_subgroup(caps,16,false),"default width hid unsupported SIMD16");
  caps=supported; caps.default_size=8;
  test_ok(require_kernel_subgroup(caps,16,true));
  caps=supported; caps.max_size=8;
  test_require(!require_kernel_subgroup(caps,16,false),"size above supported range accepted");
  caps=supported; caps.size_control=false;
  test_require(!require_kernel_subgroup(caps,16,false),"disabled size control accepted");
  caps=supported; caps.required_size_stages=VK_SHADER_STAGE_FRAGMENT_BIT;
  test_require(!require_kernel_subgroup(caps,16,false),"compute required-size stage unavailable");
  caps=supported; caps.supported_stages=0;
  test_require(!require_kernel_subgroup(caps,16,false),"compute subgroup operations unavailable");
  caps=supported; caps.full_subgroups=false;
  test_ok(require_kernel_subgroup(caps,16,false));
  test_require(!require_kernel_subgroup(caps,16,true),"disabled full subgroups accepted");
  for (uint32_t width : {0u,4u,12u,64u})
    test_require(!require_kernel_subgroup(supported,width,false),"unsupported shader width accepted");

  std::array<VkPipelineExecutablePropertiesKHR,2> executables{};
  for (auto& e : executables) e.subgroupSize=16;
  test_ok(require_subgroup_executables(executables,16));
  executables[1].subgroupSize=8;
  test_require(!require_subgroup_executables(executables,16),"mixed executable widths accepted");
  executables[1].subgroupSize=0;
  test_require(!require_subgroup_executables(executables,16),"unknown executable width accepted");
  for (auto& e : executables) e.subgroupSize=8;
  test_ok(require_subgroup_executables(executables,8));
  test_require(!require_subgroup_executables(executables,16),"compiled SIMD8 accepted as SIMD16");
  test_require(!require_subgroup_executables({},16),"empty executable query accepted as proof");
  std::cout << "PASS explicit subgroup capability/ABI and executable-width validation\n";
  return true;
}
}

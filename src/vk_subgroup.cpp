#include "vk_subgroup.hpp"
#include "specialization_ids.hpp"
#include <bit>
#include <algorithm>
#include <string>

namespace zero {
uint32_t kernel_subgroup_size(std::string_view module, uint32_t operation) {
  module.remove_prefix(module.find_last_of("/\\")+1);
  if (module.ends_with(".spv")) module.remove_suffix(4);
  if (module=="q2_head_score") return Q2_HEAD_SCORE_SUBGROUP;
  if (module=="inkling_moe_gate_decode16") return 16;
  if (module=="q2_head_select" || module=="q8_head_rescore" || module=="mtp_head_confidence")
    return Q2_HEAD_SCORE_SUBGROUP;
  if (module=="fused_attention_proj" && operation!=UINT32_MAX &&
      (operation&INKLING_ATTENTION_SIMD8)) return 8;
  constexpr std::string_view narrow[] = {
      "mtp_qk", "moe_megakernel", "moe_xmx_megakernel_fp16", "moe_route", "moe_route_finalize", "moe_gate_up", "moe_down",
      "block_ops","embedding_norm","mtp_ops","inkling_sample",
      "fused_qkv_post","fused_attention_boundary","fused_attention_boundary_prefill","fused_attention_boundary_prefill_staged",
      "embedding_norm_bf16", "lm_head_bf16", "lm_head_q8_decode",
      "loop_gate_decode", "loop_gate_prefill", "fused_attention_proj_decode", "fused_attention_proj_sliding_decode", "fused_qkv_post_decode", "attention_input_pack", "fused_attention_proj_xmx",
      "dense_input_pack", "dense_prefill_xmx", "qwen35_q8_xmx", "qwen35_attn", "qwen35_gdn",
      "fused_loop_norm", "inkling_moe_down_output", "mtp_attention", "boundary_loop_down", "depth_loop_down",
      "loop_gate", "fused_gqa_output", "fused_gqa_decode", "fused_moe_output", "inkling_moe_reduce",
      "inkling_moe_compact", "inkling_moe_compact_prefill", "inkling_moe_compact_gather",
      "inkling_moe_compact_epilogue", "inkling_moe_fallback", "inkling_moe_fallback_down_pack",
      "inkling_moe_pack", "inkling_moe_gather_pack", "inkling_moe_route", "inkling_greedy",
      "mtp_markov", "mtp_dense", "q4k_decode_test", "nvfp4_decode_test", "packed_nvfp4_test", "xmx_nvfp4_test",
      "inkling_moe_prefill2_gate_pack", "inkling_moe_prefill2_down_pack",
      "inkling_moe_prefill2_gate_q8_pack", "inkling_moe_prefill2_down_q8_pack",
      "inkling_moe_prefill8_gate_q8_pack", "inkling_moe_prefill8_down_q8_pack",
      "inkling_moe_prefill4_gate_q8_pack", "inkling_moe_prefill4_down_q8_pack",
      "inkling_moe_gate", "inkling_moe_gate_pack", "inkling_moe_down",
      "inkling_moe_xmx_gate", "inkling_moe_xmx_down",
      "inkling_moe_xmx_down_finish", "inkling_moe_down_finish",
      "inkling_moe_prefill_bucket_gate", "inkling_moe_prefill_bucket_down",
      "inkling_moe_prefill8_gate", "inkling_moe_prefill8_down",
      "inkling_moe_prefill4_gate", "inkling_moe_prefill4_down",
      "inkling_moe_prefill8_gate_pack", "inkling_moe_prefill8_down_pack",
      "inkling_moe_prefill4_gate_pack", "inkling_moe_prefill4_down_pack",
      "xmx_int8_simd8_map",
      "native_quant_nvfp4", "native_quant_mxfp8",
      "moe_xmx_megakernel_int8",
      "inkling_moe_m1_pack", "inkling_moe_m1_xmx", "inkling_moe_m1_xmx_fallback", "xmx_decode_coefficients",
      "xmx_decode_inactive_rows",
      "q8_int8_head",
      "q8_int8_batch",
      "q8_int8_batch_prepare",
      "inkling_moe_m1_xmx_global", "inkling_moe_m1_reduce",
      "inkling_moe_down_decode", "inkling_moe_gate_decode", "inkling_moe_gate_virtual16", "inkling_moe_down_output_virtual16",
      "inkling_router_bf16", "inkling_router_top8_bf16", "inkling_route_top8", "inkling_route_top8_pack", "loop_down", "loop_down_bf16", "loop_down_bf16_prefill", "loop_down_grouped", "loop_down_qkv", "loop_down_qkv_grouped"};
  return std::ranges::find(narrow,module)!=std::end(narrow) ? 8 : kLegacySubgroupSize;
}
Status require_kernel_subgroup(const ComputeSubgroupSupport& support, uint32_t requested, bool full) {
  if (!std::has_single_bit(requested)) return failure("subgroup size must be a nonzero power of two");
  if (!support.size_control || !(support.supported_stages&VK_SHADER_STAGE_COMPUTE_BIT) ||
      !(support.required_size_stages&VK_SHADER_STAGE_COMPUTE_BIT) ||
      requested<support.min_size || requested>support.max_size || !support.max_workgroup_subgroups)
    return failure("explicit compute subgroup size "+std::to_string(requested)+" is unavailable",ErrorCode::unsupported);
  if (full && !support.full_subgroups)
    return failure("compute full subgroups feature is not enabled",ErrorCode::unsupported);
  return {};
}
Status require_subgroup_executables(std::span<const VkPipelineExecutablePropertiesKHR> executables,uint32_t requested) {
  if (executables.empty()) return failure("no pipeline executable subgroup width reported",ErrorCode::validation);
  for (const auto& executable : executables)
    if (executable.subgroupSize!=requested)
      return failure("pipeline executable subgroup size "+std::to_string(executable.subgroupSize)+
          " differs from requested "+std::to_string(requested),ErrorCode::validation);
  return {};
}
}

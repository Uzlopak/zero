#include "model_gpu.hpp"
#include "specialization_ids.hpp"
#include <bit>
#include <cstring>

namespace zero {
Result<bool> ModelGpu::record_compact_gate(std::span<const LoopGateBranch> gates,
    const Buffer& messages, uint32_t slot) {
  const size_t h=c_.hidden, r=c_.rank, branches=gates.size();
  const bool prefill=m_==INKLING_DEFAULT_PREFILL_BATCH || (m_==INKLING_SMALL_VERIFY_BATCH && branches==3);
  if ((m_!=1 && !prefill) || h!=2304 || r!=64 || !ctx_.xmx_anv_accumulator_layout() ||
      !require_kernel_subgroup(ctx_.subgroup_support(),8,true))
    return false;
  if (prefill) {
    const auto& limits=ctx_.properties().limits;
    if (limits.maxComputeWorkGroupInvocations<INKLING_LOOP_GATE_PREFILL_THREADS ||
        limits.maxComputeWorkGroupSize[0]<INKLING_LOOP_GATE_PREFILL_THREADS ||
        ctx_.subgroup_support().max_workgroup_subgroups<INKLING_LOOP_GATE_PREFILL_THREADS/8 ||
        limits.maxComputeSharedMemorySize<(h+16u)*2u*sizeof(float)) return false;
  }
  if ((branches!=1 && branches!=3) || slot>=4) return failure("invalid compact loop gate branches");
  for (const auto& gate : gates) {
    if (gate.gain.k!=r || gate.gain.n!=h || gate.forget.k!=r || gate.forget.n!=h ||
        gate.norm.k!=h || gate.norm.n!=1) return false;
    for (const auto& w : {gate.gain,gate.forget,gate.norm}) {
      if (w.type!=GgufType::F32 || !w.payload || !w.payload->mapped() ||
          w.payload->size()<size_t(w.k)*w.n*sizeof(float)) return false;
    }
    // Store just the upper half when every coefficient round-trips exactly.
    // Generic F32 weights keep their original path and full precision.
    for (const auto& w : {gate.gain,gate.forget})
      for (float v : std::span(w.payload->data<float>(),h*r))
        if (std::bit_cast<uint32_t>(v)&0xffffu) return false;
  }

  // Each branch stores H rows of R gain/forget pairs followed by H FP32 norm weights.
  ZERO_ASSIGN(weights,allocate(branches*h*(r+1),true));
  for (size_t b=0;b<branches;++b) {
    auto* out=weights->data<uint32_t>()+b*h*(r+1);
    const auto* g=gates[b].gain.payload->data<float>();
    const auto* f=gates[b].forget.payload->data<float>();
    for (size_t i=0;i<h*r;++i)
      out[i]=(std::bit_cast<uint32_t>(g[i])>>16) | (std::bit_cast<uint32_t>(f[i])&0xffff0000u);
    std::memcpy(out+h*r,gates[b].norm.payload->mapped(),h*sizeof(float));
  }
  const bool qkv=branches==3;
  const uint32_t roles=qkv?1u:0u;
  if (prefill) {
    const PipelineSpec spec{m_,c_.hidden,c_.rank,slot+1,roles};
    const std::array grid{m_/2u,uint32_t(branches),1u};
    // The rank producer publishes its FP32 rows to this dispatch. Both tokens
    // retain their raw normalized outputs for the following projections and repair paths.
    if (qkv) {
      ZERO_CHECK(batch_.add("loop_qkv_gate_norm","loop_gate_prefill",spec,grid,
          {{0,*gates[0].rank},{1,*weights},{3,*gates[0].input},{4,messages},{5,*gates[0].output,true},
           {7,*norm_parameters_},{8,*gates[1].rank},{9,*gates[2].rank},{10,*gates[1].input},
           {11,*gates[2].input},{12,*gates[1].output,true},{13,*gates[2].output,true}}));
    } else {
      ZERO_CHECK(batch_.add("loop_gate_norm","loop_gate_prefill",spec,grid,
          {{0,*gates[0].rank},{1,*weights},{3,*gates[0].input},{4,messages},{5,*gates[0].output,true},
           {7,*norm_parameters_}}));
    }
    return true;
  }
  const PipelineSpec blend{1,c_.hidden,c_.rank,slot+1,roles};
  const std::array grid{qkv?16u:32u,uint32_t(branches),1u};
  if (qkv) {
    ZERO_CHECK(batch_.add("loop_qkv_gate_blend","loop_gate_decode",blend,grid,
        {{0,*gates[0].rank},{1,*weights},{3,*gates[0].input},{4,messages},{5,*gates[0].output,true},
         {8,*gates[1].rank},{9,*gates[2].rank},{10,*gates[1].input},{11,*gates[2].input},
         {12,*gates[1].output,true},{13,*gates[2].output,true}}));
  } else {
    ZERO_CHECK(batch_.add("loop_gate_blend","loop_gate_decode",blend,grid,
        {{0,*gates[0].rank},{1,*weights},{3,*gates[0].input},{4,messages},{5,*gates[0].output,true}}));
  }
  // The graph's compute barrier publishes each branch's raw blend. RMS reads
  // and normalizes that same output SSBO in place, one workgroup per branch.
  const PipelineSpec rms{1,c_.hidden,c_.rank,slot+1,roles|INKLING_LOOP_GATE_RMS};
  const std::array rms_grid{1u,uint32_t(branches),1u};
  if (qkv) {
    ZERO_CHECK(batch_.add("loop_qkv_gate_norm","loop_gate_decode",rms,rms_grid,
        {{1,*weights},{5,*gates[0].output,true},{7,*norm_parameters_},{12,*gates[1].output,true},{13,*gates[2].output,true}}));
  } else {
    ZERO_CHECK(batch_.add("loop_gate_norm","loop_gate_decode",rms,rms_grid,
        {{1,*weights},{5,*gates[0].output,true},{7,*norm_parameters_}}));
  }
  return true;
}
}

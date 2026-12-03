#include "dispatch_traffic_internal.hpp"
#include "specialization_ids.hpp"

namespace zero::traffic_detail {
Result<std::optional<ModeledTraffic>> moe(const RecordedDispatch& d,TrafficContext context) {
  const auto [m,h,i,e,format]=d.specialization;
  const bool gate=d.shader=="inkling_moe_gate" || d.shader=="inkling_moe_gate_decode" || d.shader=="inkling_moe_gate_virtual16";
  const bool output=d.shader=="inkling_moe_down_decode" || d.shader=="inkling_moe_down_output" || d.shader=="inkling_moe_down_output_virtual16";
  if(!m || !h || !i || h%64 || i%64 || (format&INKLING_MOE_FALLBACK)) return std::optional<ModeledTraffic>{};
  const uint64_t top=d.tensor_shape.moe_top_k?d.tensor_shape.moe_top_k:output?0:d.grid[1]/m;
  const uint64_t experts=d.tensor_shape.moe_experts?d.tensor_shape.moe_experts:output?0:e;
  if(!top || !experts || top>experts || (output && m!=1)) return std::optional<ModeledTraffic>{};
  if(uint64_t(m)*top>UINT32_MAX) return failure("MoE traffic route count exceeds grid range");
  if(d.grid!=std::array{uint32_t(groups(gate?i:h,8)),uint32_t(output?1:uint64_t(m)*top),1u})
    return std::optional<ModeledTraffic>{};
  const uint64_t active=m==1?1:std::min(m,context.active_tokens.value_or(m));
  const uint64_t block_bytes=(format&INKLING_MOE_Q8_FORMAT)?68:36;
  ZERO_ASSIGN(expert_bytes,product({gate?2u:1u,h,i/64,block_bytes}));
  Model model{d,{0,0,"algorithmic MoE: one quantized matrix per active token/expert pair, includes Q8_0 FP16 scales or NVFP4 scale bytes; FP32 activations per output row; no cross-route cache assumption; excludes routing/control/global-scale scalars"}};
  const uint64_t shard=format&0x1fffffffu;
  const uint64_t shards=shard?groups(experts,shard):1;
  if(shards>4) return failure("MoE traffic exceeds weight shard bindings");
  for(uint32_t s=0;s<shards;++s)
    ZERO_CHECK(model.require(s+1,{shard?std::min(shard,experts-s*shard):experts,expert_bytes}));
  ZERO_CHECK(model.require(9,{m,top,8}));
  ZERO_CHECK(model.require(gate?0:6,{m,gate?1:top,gate?h:i,4}));
  ZERO_CHECK(model.require(gate?6:5,{m,gate?top:output?1:top,gate?i:h,4}));
  ZERO_CHECK(model.read({active,top,expert_bytes}));
  ZERO_CHECK(model.read({active,top,h,i,4})); // Gate/Up share the same activation load.
  ZERO_CHECK(model.write({active,gate?top:output?1:top,gate?i:h,4}));
  const uint32_t frames=e>>INKLING_DOWN_EPILOGUE_SHIFT,taps=e&INKLING_DOWN_EPILOGUE_MASK;
  if(output && frames) {
    if(!context.context_begin) return std::optional<ModeledTraffic>{};
    if(!taps || taps>frames) return failure("invalid fused down epilogue shape");
    const auto history=std::min(*context.context_begin,taps-1);
    ZERO_CHECK(model.require(12,{frames,h,4}));ZERO_CHECK(model.require(13,{h,4}));
    ZERO_CHECK(model.require(14,{taps,h,4}));
    ZERO_CHECK(model.read({h,uint64_t(history)+taps+1,4}));
    ZERO_CHECK(model.write({h,4}));
    model.value.provenance+="; includes valid ShortConv history, taps, residual and history publication";
  }
  return std::optional{std::move(model.value)};
}
}

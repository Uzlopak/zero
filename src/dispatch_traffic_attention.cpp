#include "dispatch_traffic_internal.hpp"
#include "specialization_ids.hpp"

namespace zero::traffic_detail {
Result<std::optional<ModeledTraffic>> attention(const RecordedDispatch& d,TrafficContext context) {
  const auto [m,k,q,kv,format]=d.specialization;
  const bool sliding=d.shader=="fused_attention_proj_sliding_decode";
  if (sliding || d.shader=="fused_attention_proj_decode") {
    if (m!=1 || k!=2304 || q!=3072 || kv!=1024 || format!=0 ||
        d.grid!=std::array{sliding?1075u:1083u,1u,1u}) return std::optional<ModeledTraffic>{};
    Model model{d,{0,0,"algorithmic attention decode: direct activation and packed weight reads per dispatched output row"}};
    const uint32_t sink=q/128, relative=sink*16, taps=kv/128*4;
    const uint32_t active=std::min(m,context.active_tokens.value_or(m));
    const std::array rows{q,kv,kv,q,sink,relative,taps,taps};
    const std::array bindings{7u,8u,9u,11u,12u,13u,14u,15u};
    for (uint32_t i=0;i<(sliding?6u:8u);++i) {
      ZERO_CHECK(model.projection(k,rows[i],i==4 || i>=6?30u:8u,active,active,active));
      ZERO_CHECK(model.require(bindings[i],{rows[i],4}));
    }
    for (uint32_t i=0;i<3;++i) { ZERO_CHECK(model.require(i,{k,4})); }
    ZERO_CHECK(model.weights(3,4,k,q+2*kv,8));
    ZERO_CHECK(model.require(5,{k,q}));
    if (sliding) {
      ZERO_CHECK(model.require(6,{k,q/16}));
      ZERO_CHECK(model.require(14,{k,relative}));
      ZERO_CHECK(model.require(15,{k,relative/16+2*sink}));
    } else {
      ZERO_CHECK(model.require(6,{k,(q+relative)/16+relative+2*(sink+2*taps)}));
    }
    return std::optional{std::move(model.value)};
  }
  const auto& aux=d.tensor_shape.auxiliary_rows;
  if(!m || !k || !q || !kv || !aux[0] || !aux[1] || !aux[2]) return std::optional<ModeledTraffic>{};
  const std::array<uint32_t,6> rows{q,kv,kv,aux[0],aux[1],aux[2]};
  const std::array<uint32_t,6> type{format&31u,format&31u,format&31u,
      (format>>5)&31u,(format>>10)&31u,(format>>15)&31u};
  Model model{d,{0,0,"algorithmic fused attention: six explicit matrix shapes/types; quantized blocks per token tile; masked output tails, padded tile input reads and direct M1 QKV reads per output row; excludes scalar metadata"}};
  uint64_t grid=0,aux_payload=0,aux_scales=0;
  const uint64_t active=std::min(m,context.active_tokens.value_or(m));
  for(uint32_t role=0;role<6;++role) {
    if(!matrix_type(type[role])) return std::optional<ModeledTraffic>{};
    if(type[role]==8 && k%32) return failure("Q8 attention K is not block aligned");
    const uint32_t range=role<3?0:role-2;
    const bool staged=type[role]==8 && (format&(1u<<(20+range)));
    if(staged && m>8) return std::optional<ModeledTraffic>{};
    const uint64_t tile=staged?m:type[role]==8 && m>1?(m==64?INKLING_ATTENTION_PREFILL_TILE:
        m==8?INKLING_ATTENTION_SMALL_PREFILL_TILE:INKLING_DENSE_PREFILL_TILE):1;
    const uint64_t copies=groups(active,tile);
    const uint64_t computed=type[role]==8 && m>1 && m<8 && !staged?copies*tile:active;
    if(computed>m) return failure("attention token tile exceeds padded input shape");
    grid+=groups(rows[role],staged?INKLING_Q8_STAGED_ROWS:8)*groups(m,tile);
    ZERO_CHECK(model.projection(k,rows[role],type[role],copies,computed,active,
        staged?4:1));
    ZERO_CHECK(model.require(role==1?1u:role==2?2u:0u,{m,k,4}));
    ZERO_CHECK(model.require(role<3?7+role:8+role,{m,rows[role],4}));
    if(role>=3) {
      ZERO_ASSIGN(bytes,product({k,rows[role],type[role]==8?1u:type[role]==0?4u:2u}));
      ZERO_ASSIGN(aligned,product({groups(aux_payload,16),16}));
      ZERO_ASSIGN(total,add(aligned,bytes));aux_payload=total;
      if(type[role]==8) {
        ZERO_ASSIGN(blocks,product({k/32,rows[role]}));
        ZERO_ASSIGN(scale,product({groups(blocks,2),4}));
        ZERO_ASSIGN(scales,add(aux_scales,scale));aux_scales=scales;
      }
    }
  }
  if(grid>UINT32_MAX || d.grid!=std::array{uint32_t(grid),1u,1u}) return std::optional<ModeledTraffic>{};
  ZERO_CHECK(model.weights(3,4,k,uint64_t(q)+2ull*kv,type[0]));
  ZERO_ASSIGN(payload,product({groups(aux_payload,16),16}));
  ZERO_CHECK(model.require(5,{payload}));ZERO_CHECK(model.require(6,{aux_scales}));
  return std::optional{std::move(model.value)};
}
}

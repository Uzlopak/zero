#include "dispatch_traffic_internal.hpp"
#include "specialization_ids.hpp"

namespace zero::traffic_detail {
Result<std::optional<ModeledTraffic>> dense(const RecordedDispatch& d,TrafficContext context) {
  const auto [m,k,n,kv,format]=d.specialization;
  const bool head=d.shader=="lm_head_q8" || d.shader=="lm_head_q8_decode" || d.shader=="lm_head_q8_staged";
  const bool prefill=d.shader=="dense_prefill" || d.shader=="dense_prefill_simd";
  const bool qkv=!head && format==INKLING_DENSE_Q8_QKV;
  const uint32_t type=head || qkv?8:format;
  const uint32_t op=format&~uint32_t(INKLING_Q8_HEAD_EPILOGUE);
  const bool staged=head && d.shader=="lm_head_q8_staged";
  const bool epilogue=head && (format&INKLING_Q8_HEAD_EPILOGUE);
  if(!m || !k || !n || !matrix_type(type) || (prefill && type!=8) ||
      (head && (staged?op!=INKLING_Q8_STAGED_OP:op!=0 && op!=3))) return std::optional<ModeledTraffic>{};
  if(type==8 && k%32) return failure("Q8 projection K is not block aligned");
  if(staged && !kv) return failure("staged weight offset must encode first row plus one");
  const uint64_t active=std::min(m,context.active_tokens.value_or(m));
  const uint64_t tile=staged?m:head?(op==3?2:1):prefill?(d.shader=="dense_prefill_simd"?4:INKLING_DENSE_PREFILL_TILE):1;
  // dense_proj and an unfused scalar head process the full padded specialization.
  const uint64_t output=prefill || staged || (head && (op==3 || (epilogue && m>1)))?active:m;
  const uint64_t copies=groups(output,tile),computed=prefill?copies*tile:output;
  if(computed>m) return failure("prefill token tile exceeds padded input shape");
  const bool tiled_decode=d.shader=="lm_head_q8_decode" && n>=INKLING_Q8_DECODE_HEAD_TILE;
  const uint32_t head_tile=staged?INKLING_Q8_STAGED_ROWS:tiled_decode?INKLING_Q8_DECODE_HEAD_TILE:INKLING_Q8_HEAD_ROWS;
  const uint64_t xgroups=staged?groups(n,INKLING_Q8_STAGED_ROWS):groups(n,head_tile)+(qkv?2*groups(kv,8):0);
  if(d.grid!=std::array<uint32_t,3>{uint32_t(xgroups),uint32_t(staged?1:groups(m,tile)),1} ||
      (staged && m>8)) return std::optional<ModeledTraffic>{};
  Model model{d,{0,0,"algorithmic Q8_0 (34 bytes/32 weights), F32/F16/BF16 matrix reads per token tile; FP32 inputs per output row including padded tile rows; staged four-row or tiled decode input reuse; excludes scalar control and compiler word-load duplication"}};
  const uint64_t total_rows=uint64_t(n)+(qkv?2ull*kv:0);
  // Staged mode's fourth specialization field is the first weight row + 1.
  // Validate the accessed window, while counting only the selected matrix rows.
  ZERO_CHECK(model.weights(1,2,k,total_rows+(staged?uint64_t(kv)-1:0),type));
  ZERO_CHECK(model.require(0,{m,k,4})); ZERO_CHECK(model.require(3,{m,n,4}));
  ZERO_CHECK(model.projection(k,n,type,copies,computed,output,staged?4:tiled_decode?head_tile:1));
  if(qkv) for(auto [input,out]:{std::pair{4u,6u},std::pair{5u,7u}}) {
    ZERO_CHECK(model.require(input,{m,k,4}));ZERO_CHECK(model.require(out,{m,kv,4}));
    ZERO_CHECK(model.projection(k,kv,type,copies,computed,output));
  }
  if(epilogue) {
    const uint32_t visible=d.tensor_shape.head_visible_vocab;
    if(visible>n) return failure("LM head visible vocabulary exceeds rows");
    if(!visible && model.capacity(5)) return std::optional<ModeledTraffic>{};
    if(visible) {
      const auto partials=groups(visible,head_tile);
      ZERO_CHECK(model.require(5,{m,partials,8}));ZERO_CHECK(model.write({output,partials,8}));
    }
  }
  return std::optional{std::move(model.value)};
}
}

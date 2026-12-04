#include "model_gpu.hpp"
#include "specialization_ids.hpp"
#include <array>
#include <bit>
#include <cstdlib>

namespace zero {
Result<ModelHeadResult> ModelGpu::lm_head(const Buffer& input, ModelMatrix matrix,
                                  uint32_t rows, uint32_t visible_vocab,std::string_view name) {
  const bool q8=matrix.type==GgufType::Q8_0;
  if (!rows || rows>m_ || (!q8 && matrix.type!=GgufType::BF16) || !matrix.payload ||
      (q8 && !matrix.scales) ||
      !matrix.k || matrix.k%32 || !matrix.n || visible_vocab>matrix.n ||
      uint64_t(matrix.k)*matrix.n>UINT32_MAX || uint64_t(rows)*matrix.k>UINT32_MAX ||
      uint64_t(rows)*matrix.n>UINT32_MAX ||
      input.size()<size_t(rows)*matrix.k*sizeof(float) ||
      matrix.payload->size()<uint64_t(matrix.k)*matrix.n*(q8?1u:2u) ||
      (q8 && matrix.scales->size()<((uint64_t(matrix.k)*matrix.n/32+1)/2)*sizeof(uint32_t)))
    return failure("invalid fused Q8_0/BF16 LM-head input or vocabulary");
  uint32_t integer_batch=int8_head_default_?1u:0u;
  if (const char* setting=std::getenv("ZERO_Q8_HEAD_INT8")) {
    ZERO_ASSIGN(value,parse_number<uint32_t>(setting,"ZERO_Q8_HEAD_INT8"));integer_batch=value;
    if (integer_batch>1) return failure("ZERO_Q8_HEAD_INT8 must be zero or one");
  }
  if (integer_batch && q8 && matrix.q8_scales_finite && rows==m_ && (rows==4 || rows==8) && matrix.k==2304 && matrix.n%8==0 &&
      can_stage_q8(matrix.k,matrix.n) && ctx_.xmx_int8_supported() && ctx_.xmx_anv_accumulator_layout())
    return int8_batch_head(input,matrix,rows,visible_vocab);
  return lm_head_reference(input,matrix,rows,visible_vocab,name,step_);
}
Result<ModelHeadResult> ModelGpu::lm_head_reference(const Buffer& input,ModelMatrix matrix,
    uint32_t rows,uint32_t visible_vocab,std::string_view name,const Buffer& step) {
  const bool q8=matrix.type==GgufType::Q8_0;
  const bool staged=q8 && rows==m_ && can_stage_q8(matrix.k,matrix.n);
  const bool decode=q8 && m_==1 && matrix.k==2304 && ctx_.xmx_anv_accumulator_layout() &&
      require_kernel_subgroup(ctx_.subgroup_support(),8,true).has_value();
  const bool tiled_decode=decode && matrix.n>=INKLING_Q8_DECODE_HEAD_TILE;
  const uint32_t tile=!q8?16u:staged?INKLING_Q8_STAGED_ROWS:
      tiled_decode?INKLING_Q8_DECODE_HEAD_TILE:INKLING_Q8_HEAD_ROWS;
  const uint32_t count=visible_vocab?(visible_vocab-1)/tile+1:0;
  ZERO_ASSIGN(logits_buffer, allocate(size_t(rows)*matrix.n));
  const auto& logits = *logits_buffer;
  const Buffer* partials = nullptr;
  if (visible_vocab) {
    ZERO_ASSIGN(buffer, allocate(size_t(rows)*count*2)); partials = buffer;
  }
  ZERO_ASSIGN(uploaded_buffer_1, kernel_upload<uint32_t>(ctx_,std::array{
      std::bit_cast<uint32_t>(c_.softcap>0?c_.softcap:0.f),visible_vocab,count,0u}));
  storage_.push_back(std::move(uploaded_buffer_1));
  const auto& parameters=storage_.back();
  const bool paired=q8 && rows>1;
  const uint32_t op=staged?INKLING_Q8_STAGED_OP:paired?3u:0u;
  const auto shader=!q8?"lm_head_bf16":staged?"lm_head_q8_staged":decode?"lm_head_q8_decode":"lm_head_q8";
  // Partial count describes visible rows; the full padded output remains
  // available to sampling/reference code. BF16 uses sixteen SIMD8 rows per WG.
  const PipelineSpec spec{rows,matrix.k,matrix.n,1,op|INKLING_Q8_HEAD_EPILOGUE};
  const std::array grid{(matrix.n-1)/tile+1,staged?1u:paired?(rows+1)/2:rows,1u};
  const auto record=[&](std::initializer_list<KernelBinding> bindings) -> Status {
    return batch_.add(name.empty()?(visible_vocab?"lm_head_softcap_argmax":"lm_head_softcap"):std::string(name),shader,spec,grid,bindings,
               matrix.payload->size()+(q8?matrix.scales->size():0)+input.size(),nullptr,0,
               {.head_visible_vocab=visible_vocab});
  };
  if (partials) ZERO_CHECK(record({{0,input},{1,*matrix.payload},{2,q8?*matrix.scales:*matrix.payload},{3,logits,true},
                        {4,parameters},{5,*partials,true},{10,step}}));
  else ZERO_CHECK(record({{0,input},{1,*matrix.payload},{2,q8?*matrix.scales:*matrix.payload},{3,logits,true},
               {4,parameters},{10,step}}));
  return ModelHeadResult{&logits,partials,count};
}
}

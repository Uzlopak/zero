#include "model_gpu.hpp"
#include "specialization_ids.hpp"
#include <array>
#include <bit>

namespace zero {
Result<ModelHeadResult> ModelGpu::lm_head(const Buffer& input, ModelMatrix matrix,
                                  uint32_t rows, uint32_t visible_vocab) {
  if (!rows || rows>m_ || matrix.type!=GgufType::Q8_0 || !matrix.payload || !matrix.scales ||
      !matrix.k || matrix.k%32 || !matrix.n || visible_vocab>matrix.n ||
      input.size()<size_t(rows)*matrix.k*sizeof(float) ||
      matrix.payload->size()<size_t(matrix.k)*matrix.n ||
      matrix.scales->size()<((size_t(matrix.k)*matrix.n/32+1)/2)*sizeof(uint32_t))
    return failure("invalid fused Q8 LM-head input or vocabulary");
  const bool staged=rows==m_ && can_stage_q8(matrix.k,matrix.n);
  const uint32_t tile=staged?INKLING_Q8_STAGED_ROWS:INKLING_Q8_HEAD_ROWS;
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
  const bool paired=rows>1;
  const uint32_t op=staged?INKLING_Q8_STAGED_OP:paired?3u:0u;
  const auto shader=staged?"lm_head_q8_staged":"lm_head_q8";
  // Offsets stay in packed-Q8 units. Partial count describes visible rows,
  // while the full padded output remains available to sampling/reference code.
  const PipelineSpec spec{rows,matrix.k,matrix.n,1,op|INKLING_Q8_HEAD_EPILOGUE};
  const std::array grid{(matrix.n-1)/tile+1,staged?1u:paired?(rows+1)/2:rows,1u};
  const auto record=[&](std::initializer_list<KernelBinding> bindings) -> Status {
    return batch_.add(visible_vocab?"lm_head_softcap_argmax":"lm_head_softcap",shader,spec,grid,bindings,
               matrix.payload->size()+matrix.scales->size()+input.size(),nullptr,0,
               {.head_visible_vocab=visible_vocab});
  };
  if (partials) ZERO_CHECK(record({{0,input},{1,*matrix.payload},{2,*matrix.scales},{3,logits,true},
                        {4,parameters},{5,*partials,true},{10,step_}}));
  else ZERO_CHECK(record({{0,input},{1,*matrix.payload},{2,*matrix.scales},{3,logits,true},
               {4,parameters},{10,step_}}));
  return ModelHeadResult{&logits,partials,count};
}
}

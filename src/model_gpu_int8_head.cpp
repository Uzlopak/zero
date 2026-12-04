#include "model_gpu.hpp"
#include "q8_int8_batch.hpp"
#include <array>
namespace zero {
Result<ModelHeadResult> ModelGpu::int8_batch_head(const Buffer& input,ModelMatrix matrix,
    uint32_t rows,uint32_t visible) {
  ZERO_ASSIGN(coefficients,allocate(size_t(rows)*matrix.k));
  ZERO_ASSIGN(scales,allocate(size_t(rows)*(matrix.k/32)));
  ZERO_ASSIGN(admitted,allocate(4));ZERO_ASSIGN(fallback,allocate(4));
  const Q8Int8BatchView encoded{*coefficients,*scales,rows,matrix.k};
  ZERO_CHECK(prepare_q8_int8_batch(batch_,input,encoded,step_,*admitted,*fallback));
  // Both paths publish the same logits SSBO. The GPU preparation sets exactly
  // one active-row count to zero on every replay, including re-admission after
  // a rejected input. KernelBatch's barriers order the publication to greedy.
  ZERO_ASSIGN(reference,lm_head_reference(input,matrix,rows,0,"Q8 INT8 guarded reference",*fallback));
  ZERO_ASSIGN(parameters,kernel_upload<float>(ctx_,std::array{c_.softcap}));
  const auto& cap=storage_.emplace_back(std::move(parameters));
  ZERO_CHECK(record_q8_int8_batch(batch_,encoded,*matrix.payload,matrix.n,cap,*reference.logits,
      *admitted,8,128,matrix.scales));
  if (!visible) return reference;
  const uint32_t count=(visible-1)/INKLING_GREEDY_CHUNK+1;
  ZERO_ASSIGN(partials,allocate(size_t(rows)*count*2));
  // Preserve the existing head-partial/merge ABI and tie/NaN semantics with
  // the maintained logits reduction. Inactive token rows remain untouched.
  ZERO_CHECK(batch_.add("Q8 INT8 greedy partials","inkling_greedy",{rows,matrix.n,visible,count,0},
      {count,rows,1},{{0,*reference.logits},{1,*partials,true},{10,step_}}));
  return ModelHeadResult{reference.logits,partials,count};
}
}

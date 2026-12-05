#include "model_gpu.hpp"
#include "specialization_ids.hpp"

namespace zero {
Result<const Buffer*> ModelGpu::attention(const Buffer& q, const Buffer& k, const Buffer& v,
                                  const Buffer& relative, const Buffer& bias, const Buffer& sink,
                                  ModelState& state, uint32_t physical, const Buffer* gate) {
  if (physical >= c_.attention.size()) return failure("invalid attention physical layer");
  const char* shader = m_ >= INKLING_EXPERT_PREFILL_BATCH ? "shortconv_gqa_expert_prefill" : "shortconv_gqa";
  const auto& a = c_.attention[physical];
  if (m_ == 1 && a.dim == INKLING_GQA_HEAD_WIDTH &&
      a.heads == INKLING_GQA_GROUP_HEADS * a.kv_heads)
    return attention_decode(q,k,v,relative,bias,sink,state,physical,gate);
  const auto& p = state.position;
  ZERO_ASSIGN(y_buffer, allocate(size_t(m_) * a.heads * a.dim));
  const auto& y = *y_buffer;
  if (a.dim == INKLING_GQA_HEAD_WIDTH && a.heads == INKLING_GQA_GROUP_HEADS * a.kv_heads) {
    const uint32_t chunks = p.data<uint32_t>()[5];
    ZERO_ASSIGN(scratch_buffer, allocate(size_t(m_) * a.heads * chunks * INKLING_GQA_PARTIAL_STRIDE));
    const auto& scratch = *scratch_buffer;
    ZERO_CHECK(batch_.add("gqa_partials",shader,{m_,a.dim,a.heads,a.kv_heads,13},{a.kv_heads,m_,chunks},
               {{0,q},{1,k},{2,v},{4,state.cache.keys()},{5,state.cache.values()},{6,relative},{7,bias},
                {9,scratch,true},{10,step_},{11,p}}));
    // Declaring cached K/V writes preserves the producer read -> append hazard,
    // in addition to the partials write -> merge read dependency.
    ZERO_CHECK(batch_.add("gqa_merge_output","fused_gqa_output",{m_,a.dim,a.heads,a.kv_heads,gate ? 1u : 0u},
               {a.heads,m_,1},{{1,k},{2,v},{3,y,true},{4,state.cache.keys(),true},{5,state.cache.values(),true},
                {8,sink},{9,scratch},{10,step_},{11,p},{12,gate ? *gate : sink}}));
    return &y;
  }
  // Keep arbitrary head widths and ratios on the independent reference path.
  ZERO_CHECK(batch_.add("gqa",shader,{m_,a.dim,a.heads,a.kv_heads,11},{a.heads,m_,1},
             {{0,q},{1,k},{2,v},{3,y,true},{4,state.cache.keys()},{5,state.cache.values()},
              {6,relative},{7,bias},{8,sink},{10,step_},{11,p}}));
  ZERO_CHECK(batch_.add("kv_append",shader,{m_,a.dim,a.heads,a.kv_heads,12},{(a.kv_heads*a.dim+127)/128,m_,1},
             {{1,k},{2,v},{4,state.cache.keys(),true},{5,state.cache.values(),true},{10,step_},{11,p}}));
  if (gate) return elementwise(y,*gate,true);
  return &y;
}
}

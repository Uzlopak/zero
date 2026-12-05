#include "model_gpu.hpp"
#include "specialization_ids.hpp"

namespace zero {
Status ModelGpu::dense_xmx(std::string name,const Buffer& input,ModelMatrix w,const Buffer& output) {
  const uint64_t values=uint64_t(w.k)*w.n;
  if (w.k%32 || w.payload->size()<values || w.scales->size()<((values/32+1)/2)*4)
    return failure("invalid dense XMX weight buffers");
  // b15: M uint row flags, then three M*K/2 uint BF16 residual planes.
  // KernelBatch tracks the pack's publication to both projection consumers;
  // exact and fallback rows own disjoint output elements on every replay.
  ZERO_ASSIGN(packed,allocate(uint64_t(m_)+3ull*m_*w.k/2));
  const PipelineSpec spec{m_,w.k,w.n,1,8};
  ZERO_CHECK(batch_.add(name+" [pack]","dense_input_pack",spec,{m_,1,1},
      {{0,input},{10,step_},{15,*packed,true}}));
  ZERO_CHECK(batch_.add(name,"dense_prefill_xmx",spec,
      {(m_+INKLING_DENSE_XMX_TOKENS-1)/INKLING_DENSE_XMX_TOKENS,
       (w.n+INKLING_DENSE_XMX_ROWS-1)/INKLING_DENSE_XMX_ROWS,1},
      {{1,*w.payload},{2,*w.scales},{3,output,true},{10,step_},{15,*packed}}));
  const auto& d=batch_.measurements().back().diagnostics;
  if (!d.workgroup_memory_stats || d.slm_bytes)
    return failure("dense XMX projection requires zero SLM",ErrorCode::unsupported);
  ZERO_CHECK(batch_.add(name+" [FP32 fallback]","dense_prefill_fallback",spec,
      {(w.n+7)/8,(m_+3)/4,1},
      {{0,input},{1,*w.payload},{2,*w.scales},{3,output,true},{10,step_},{15,*packed}}));
  return {};
}
}

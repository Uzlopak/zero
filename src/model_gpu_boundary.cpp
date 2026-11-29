#include "model_gpu.hpp"
#include "specialization_ids.hpp"
#include <array>
#include <stdexcept>

namespace zero {
std::array<const Buffer*,2> ModelGpu::attention_boundary(std::span<const Buffer* const> earlier,
    const Buffer& input, const Buffer& projected, ModelMatrix taps, Buffer& state,
    ModelMatrix queries, const ModelMatrix* norm, bool add_residual,
    const ModelMoeRouting* routing, const ModelLoopProjection* loop) {
  const auto sources = uint32_t(earlier.size())+1u;
  if (!sources || sources > 5 || !c_.hidden || !c_.taps ||
      !(m_ == 1 || m_ == 4 || m_ == 8 || m_ == INKLING_EXPERT_PREFILL_BATCH))
    throw std::invalid_argument("invalid attention boundary dimensions");
  if (!queries.payload || queries.type != GgufType::F32 || queries.k != c_.hidden || queries.n != 1)
    throw std::invalid_argument("attention boundary requires one F32 query");
  if (!taps.payload || taps.type != GgufType::F32 || taps.k != c_.taps || taps.n != c_.hidden)
    throw std::invalid_argument("attention boundary requires F32 channel-major taps");
  if (norm && (!norm->payload || norm->type != GgufType::F32 || norm->k != c_.hidden || norm->n != 1))
    throw std::invalid_argument("attention boundary requires one F32 norm row");
  const size_t bytes = size_t(m_)*c_.hidden*sizeof(float);
  // ModelState reserves the 64-row ring; narrow graphs use its 8-row prefix.
  const uint32_t frames = c_.taps-1+(m_ == INKLING_EXPERT_PREFILL_BATCH ?
      INKLING_EXPERT_PREFILL_BATCH : INKLING_PREFILL_BATCH);
  if (input.size() < bytes || projected.size() < bytes ||
      state.size() < size_t(frames)*c_.hidden*sizeof(float) ||
      queries.payload->size() < size_t(c_.hidden)*sizeof(float) ||
      taps.payload->size() < size_t(c_.hidden)*c_.taps*sizeof(float) ||
      (norm && norm->payload->size() < size_t(c_.hidden)*sizeof(float)))
    throw std::invalid_argument("attention boundary buffer size mismatch");
  if (routing && loop) throw std::invalid_argument("boundary consumers are mutually exclusive");
  if (routing) return boundary_route(earlier,input,projected,taps,state,queries,norm,add_residual,*routing);
  if (loop) {
    if (norm) throw std::invalid_argument("rank-input boundary must precede loop normalization");
    return boundary_loop(earlier,input,projected,taps,state,queries,add_residual,*loop);
  }
  const auto& residual = allocate(size_t(m_)*c_.hidden);
  const auto& mixed = allocate(size_t(m_)*c_.hidden);
  std::array<const Buffer*,5> source;
  // The current source lives in SLM; its descriptor and trailing slots are unused.
  source.fill(&residual);
  std::ranges::copy(earlier,source.begin());
  for (const auto* buffer : source)
    if (!buffer || buffer->size() < bytes)
      throw std::invalid_argument("attention boundary source is too small");
  storage_.push_back(kernel_upload<float>(ctx_,std::array{1e-6f,c_.epsilon,float(c_.taps),float(frames)}));
  // Five fields map through src/specialization_ids.hpp in vk_pipeline.cpp:
  // batch, width, taps, sources, and bits 0=weighted RMS / 1=input residual.
  batch_.add("attention_boundary","fused_attention_boundary",
      {m_,c_.hidden,c_.taps,sources,(norm ? 1u : 0u)|(add_residual ? 2u : 0u)},{m_,1,1},
      {{0,*source[0]},{1,*source[1]},{2,*source[2]},{3,*source[3]},{4,*source[4]},
       {5,*queries.payload},{6,norm ? *norm->payload : input},{7,mixed,true},{8,storage_.back()},
       {10,step_},{11,projected},{12,*taps.payload},{13,state,true},{14,residual,true},{15,input}});
  return {&residual,&mixed};
}
}

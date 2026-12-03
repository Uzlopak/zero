#include "model_gpu.hpp"
#include "specialization_ids.hpp"
#include "model_ring.hpp"
#include "model_prefill.hpp"
#include <array>

namespace zero {
Result<std::array<const Buffer*,2>> ModelGpu::attention_boundary(std::span<const Buffer* const> earlier,
    const Buffer& input, const Buffer& projected, ModelMatrix taps, Buffer& state,
    ModelMatrix queries, const ModelMatrix* norm, bool add_residual,
    const ModelMoeRouting* routing, const ModelLoopProjection* loop) {
  const auto sources = uint32_t(earlier.size())+1u;
  if (!sources || sources > 5 || !c_.hidden || !c_.taps ||
      !model_batch_width(m_))
    return failure("invalid attention boundary dimensions");
  if (!queries.payload || queries.type != GgufType::F32 || queries.k != c_.hidden || queries.n != 1)
    return failure("attention boundary requires one F32 query");
  if (!taps.payload || taps.type != GgufType::F32 || taps.k != c_.taps || taps.n != c_.hidden)
    return failure("attention boundary requires F32 channel-major taps");
  if (norm && (!norm->payload || norm->type != GgufType::F32 || norm->k != c_.hidden || norm->n != 1))
    return failure("attention boundary requires one F32 norm row");
  const size_t bytes = size_t(m_)*c_.hidden*sizeof(float);
  ZERO_ASSIGN(frames,model_ring_frames(state,c_.hidden,c_.taps,m_));
  if (input.size() < bytes || projected.size() < bytes ||
      state.size() < size_t(frames)*c_.hidden*sizeof(float) ||
      queries.payload->size() < size_t(c_.hidden)*sizeof(float) ||
      taps.payload->size() < size_t(c_.hidden)*c_.taps*sizeof(float) ||
      (norm && norm->payload->size() < size_t(c_.hidden)*sizeof(float)))
    return failure("attention boundary buffer size mismatch");
  if (routing && loop) return failure("boundary consumers are mutually exclusive");
  if (routing) return boundary_route(earlier,input,projected,taps,state,queries,norm,add_residual,*routing);
  if (loop) {
    if (norm) return failure("rank-input boundary must precede loop normalization");
    return boundary_loop(earlier,input,projected,taps,state,queries,add_residual,*loop);
  }
  ZERO_ASSIGN(residual_buffer, allocate(size_t(m_)*c_.hidden));
  const auto& residual = *residual_buffer;
  ZERO_ASSIGN(mixed_buffer, allocate(size_t(m_)*c_.hidden));
  const auto& mixed = *mixed_buffer;
  std::array<const Buffer*,5> source;
  // The current source lives in SLM; its descriptor and trailing slots are unused.
  source.fill(&residual);
  std::ranges::copy(earlier,source.begin());
  for (const auto* buffer : source)
    if (!buffer || buffer->size() < bytes)
      return failure("attention boundary source is too small");
  ZERO_ASSIGN(uploaded_buffer_1, kernel_upload<float>(ctx_,std::array{1e-6f,c_.epsilon,float(c_.taps),float(frames)}));
  storage_.push_back(std::move(uploaded_buffer_1));
  // Five fields map through src/specialization_ids.hpp in vk_pipeline.cpp:
  // batch, width, taps, sources, and bits 0=weighted RMS / 1=input residual.
  const char* shader="fused_attention_boundary";
  if (m_>=INKLING_EXPERT_PREFILL_BATCH) {
    shader="fused_attention_boundary_prefill";
    // At M256 the two-source kernel stages one earlier row and the query in SLM.
    const auto& limits=ctx_.properties().limits;
    if (m_==256 && sources==2 && c_.hidden==2304 && c_.taps==4 && norm &&
        limits.maxComputeSharedMemorySize>=28*1024 && limits.maxComputeWorkGroupInvocations>=256 &&
        limits.maxComputeWorkGroupSize[0]>=256)
      shader="fused_attention_boundary_prefill_staged";
  }
  ZERO_CHECK(batch_.add("attention_boundary",shader,
      {m_,c_.hidden,c_.taps,sources,(norm ? 1u : 0u)|(add_residual ? 2u : 0u)},{m_,1,1},
      {{0,*source[0]},{1,*source[1]},{2,*source[2]},{3,*source[3]},{4,*source[4]},
       {5,*queries.payload},{6,norm ? *norm->payload : input},{7,mixed,true},{8,storage_.back()},
       {10,step_},{11,projected},{12,*taps.payload},{13,state,true},{14,residual,true},{15,input}}));
  return std::array{&residual,&mixed};
}
}

#include "model_gpu.hpp"
#include "specialization_ids.hpp"
#include "model_ring.hpp"

namespace zero {
Result<std::array<const Buffer*,2>> ModelGpu::boundary_loop(std::span<const Buffer* const> earlier,
    const Buffer& input, const Buffer& projected, ModelMatrix taps, Buffer& state,
    ModelMatrix queries, bool add_residual, const ModelLoopProjection& loop) {
  const auto& limits = ctx_.properties().limits;
  const uint64_t h = c_.hidden, rank = c_.rank, sources = earlier.size()+1;
  const uint64_t max_values = limits.maxStorageBufferRange/sizeof(float);
  if (m_ != 1 || !h || h%4 || !rank || !c_.taps || sources > 5 ||
      rank > limits.maxComputeWorkGroupCount[0] || h > max_values/4 || rank > max_values/(2*h))
    return failure("invalid boundary loop dimensions");
  ZERO_ASSIGN(frames,model_ring_frames(state,c_.hidden,c_.taps,m_));
  const auto valid = [&](const Buffer* buffer, uint64_t count) {
    return buffer && buffer->handle() && count <= max_values &&
        buffer->size()/sizeof(float) >= count && buffer->size() <= limits.maxStorageBufferRange;
  };
  if (!valid(loop.messages,4*h) || !valid(loop.rank,rank) || !valid(loop.down.payload,2*h*rank) ||
      loop.down.type != GgufType::F32 || loop.down.k != 2*h || loop.down.n != rank ||
      loop.down.payload->size()/(2*h*sizeof(float)) != rank ||
      taps.type != GgufType::F32 || taps.k != c_.taps || taps.n != h ||
      queries.type != GgufType::F32 || queries.k != h || queries.n != 1 ||
      !valid(&input,h) || !valid(&projected,h) || !valid(&state,frames*h) ||
      !valid(taps.payload,h*c_.taps) || !valid(queries.payload,h) ||
      !step_.handle() || step_.size() < 2*sizeof(uint32_t))
    return failure("invalid boundary loop inputs, matrices or rank output");
  std::array<const Buffer*,4> source;
  source.fill(&input);
  for (size_t s = 0; s < earlier.size(); ++s) {
    if (!valid(earlier[s],h)) return failure("invalid boundary loop source");
    source[s] = earlier[s];
  }
  ZERO_ASSIGN(residual_buffer, allocate(h));
  const auto& residual = *residual_buffer;
  ZERO_ASSIGN(mixed_buffer, allocate(h));
  const auto& mixed = *mixed_buffer;
  ZERO_ASSIGN(uploaded_buffer_1, kernel_upload<float>(ctx_,std::array{1e-6f,c_.epsilon,float(c_.taps),float(frames)}));
  storage_.push_back(std::move(uploaded_buffer_1));
  const auto& params = storage_.back();
  // Five fields use src/specialization_ids.hpp via vk_pipeline.cpp. Down's
  // descriptor length carries its rank count; preserve one SIMD16 WG per row.
  ZERO_CHECK(batch_.add("boundary_loop_down","boundary_loop_down",{1,c_.hidden,c_.taps,uint32_t(sources),add_residual?2u:0u},
      {c_.rank,1,1},{{0,*source[0]},{1,*source[1]},{2,*source[2]},{3,*source[3]},
       {4,*loop.messages},{5,*queries.payload},{6,*loop.down.payload},{7,mixed,true},{8,params},
       {9,*loop.rank,true},{10,step_},{11,projected},{12,*taps.payload},{13,state,true},
       {14,residual,true},{15,input}}));
  return std::array{&residual,&mixed};
}
}

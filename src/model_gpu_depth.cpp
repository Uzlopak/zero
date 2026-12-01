#include "model_gpu.hpp"
#include <array>

namespace zero {
Result<const Buffer*> ModelGpu::mix(std::span<const Buffer* const> earlier, const Buffer& current,
                            ModelMatrix queries, const ModelMatrix* norm,
                            uint32_t selected_query) {
  const auto sources = uint32_t(earlier.size()) + 1u;
  if (sources > 5) return failure("Inkling depth bank exceeds five sources");
  if (!queries.payload || !queries.scales || queries.k != c_.hidden ||
      !queries.n || queries.n > 4 ||
      (selected_query != UINT32_MAX && selected_query >= queries.n))
    return failure("invalid fused depth query matrix or selection");
  if (queries.type != GgufType::F32 && queries.type != GgufType::F16 &&
      queries.type != GgufType::BF16 && queries.type != GgufType::Q8_0)
    return failure("unsupported fused depth query type");
  if (queries.type == GgufType::Q8_0 && c_.hidden % 32)
    return failure("fused depth Q8 query width must be divisible by 32");
  // Existing block_ops RMS weights and real model norm tensors are FP32.
  if (norm && (!norm->payload || norm->type != GgufType::F32 ||
               norm->k != c_.hidden || norm->n != 1))
    return failure("fused depth RMS requires one F32 norm row");
  std::array<const Buffer*,5> inputs;
  inputs.fill(&current);
  std::ranges::copy(earlier,inputs.begin());
  const size_t input_bytes = size_t(m_) * c_.hidden * sizeof(float);
  for (const auto* input : inputs)
    if (!input || input->size() < input_bytes)
      return failure("fused depth source buffer is too small");
  const uint32_t rows = selected_query == UINT32_MAX ? queries.n : 1u;
  ZERO_ASSIGN(output_buffer, allocate(size_t(m_) * rows * c_.hidden));
  const auto& output = *output_buffer;
  ZERO_ASSIGN(uploaded_buffer_1, kernel_upload<float>(ctx_,std::array{1e-6f,c_.epsilon}));
  storage_.push_back(std::move(uploaded_buffer_1));
  const auto& parameters = storage_.back();
  // Shader ABI: type in bits 0..7, weighted RMS bit 8, selection bit 9,
  // selected query in bits 10..11. The five PipelineSpec fields use the
  // shared IDs from src/specialization_ids.hpp through vk_pipeline.cpp.
  const uint32_t format = uint32_t(queries.type) | (norm ? 256u : 0u) |
      (selected_query == UINT32_MAX ? 0u : 512u | (selected_query << 10u));
  ZERO_CHECK(batch_.add(norm ? "depth_mix_norm" : "depth_mix",m_>=INKLING_EXPERT_PREFILL_BATCH?"fused_depth_prefill":"fused_depth",
      {m_,c_.hidden,queries.n,sources,format},{m_,rows,1},
      {{0,*inputs[0]},{1,*inputs[1]},{2,*inputs[2]},{3,*inputs[3]},{4,*inputs[4]},
       {5,*queries.payload},{6,norm ? *norm->payload : current},{7,output,true},
       {8,parameters},{9,*queries.scales},{10,step_}}));
  return &output;
}
}

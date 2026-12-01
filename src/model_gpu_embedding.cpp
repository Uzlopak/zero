#include "model_gpu.hpp"
#include "model_prefill.hpp"
#include <limits>

namespace zero {
Result<const Buffer*> ModelGpu::embed_norm(const Buffer& step, const Buffer& greedy,
                                  ModelMatrix embedding, ModelMatrix norm) {
  const uint32_t k = embedding.k;
  if (!model_batch_width(m_) ||
      embedding.type != GgufType::Q8_0 || !k || k%32 || k != c_.hidden || !embedding.n ||
      !embedding.payload || !embedding.scales || !norm.payload ||
      norm.type != GgufType::F32 || norm.k != k || norm.n != 1)
    return failure("embedding_norm requires Q8_0 embeddings and one F32 norm row");
  const uint64_t values = uint64_t(k)*embedding.n;
  const uint64_t blocks = values/32;
  // Shader addresses are uint element/panel indices; descriptor byte ranges
  // stay in host 64-bit units. The step includes a four-word OP2 header and
  // ceil(M/4) complete token-ID quads, separate from the retained greedy bank.
  if (values > std::numeric_limits<uint32_t>::max() ||
      uint64_t(m_)*k > std::numeric_limits<uint32_t>::max() ||
      embedding.payload->size() < values || embedding.scales->size() < ((blocks+1)/2)*4 ||
      norm.payload->size() < uint64_t(k)*4 || step.size() < uint64_t(4+((m_+3)/4)*4)*4 ||
      greedy.size() < sizeof(uint32_t) || greedy.size()%sizeof(uint32_t))
    return failure("embedding_norm buffer bounds mismatch");
  if ((uint64_t(k)+8)*sizeof(float) > ctx_.properties().limits.maxComputeSharedMemorySize)
    return failure("embedding_norm shared memory exceeds device limit");
  ZERO_ASSIGN(output_buffer, allocate(size_t(m_)*k));
  const auto& output = *output_buffer;
  // Five entries use src/specialization_ids.hpp through vk_pipeline.cpp:
  // M, embedding width K, vocabulary rows N, weighted=1, format=0.
  ZERO_CHECK(batch_.add("embedding_norm","embedding_norm",{m_,k,embedding.n,1,0},{m_,1,1},
      {{0,step},{1,*embedding.payload},{2,*embedding.scales},{3,output,true},
       {4,*norm.payload},{5,*norm_parameters_},{11,greedy}}));
  return &output;
}
}

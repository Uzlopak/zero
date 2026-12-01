#include "model_gpu.hpp"

#include <algorithm>
#include <array>

namespace zero {
namespace {
// Five source bindings per bank complete the sixteen-binding ABI.
constexpr uint32_t kBankSources = 5;
constexpr uint32_t kMessageQueries = 4;
}

Result<ModelDepthPair> ModelGpu::mix_pair(std::span<const Buffer* const> attention_earlier,
    const Buffer& attention_current, ModelMatrix attention_queries,
    std::span<const Buffer* const> message_earlier, const Buffer& message_current,
    ModelMatrix message_queries, uint32_t attention_selected) {
  const auto attention_sources = uint32_t(attention_earlier.size()) + 1u;
  const auto message_sources = uint32_t(message_earlier.size()) + 1u;
  if (attention_earlier.size() >= kBankSources || message_earlier.size() >= kBankSources)
    return failure("Inkling depth bank exceeds five sources");
  const auto valid = [&](ModelMatrix q) {
    return q.payload && q.k == c_.hidden && q.n && q.type == GgufType::F32 &&
           q.payload->size() >= size_t(q.k) * q.n * sizeof(float);
  };
  const bool selecting = attention_selected != UINT32_MAX;
  if (!valid(attention_queries) || !valid(message_queries) || message_queries.n != kMessageQueries ||
      (selecting ? attention_selected >= attention_queries.n : attention_queries.n != 1))
    return failure("paired depth mix needs F32 queries: one attention row and four message rows");
  std::array<const Buffer*,kBankSources> attention, message;
  attention.fill(&attention_current);
  message.fill(&message_current);
  std::ranges::copy(attention_earlier, attention.begin());
  std::ranges::copy(message_earlier, message.begin());
  const size_t input_bytes = size_t(m_) * c_.hidden * sizeof(float);
  for (const auto& bank : {attention, message})
    for (const auto* input : bank)
      if (!input || input->size() < input_bytes)
        return failure("paired depth source buffer is too small");
  ZERO_ASSIGN(attention_output, allocate(size_t(m_) * c_.hidden));
  ZERO_ASSIGN(message_output, allocate(size_t(m_) * kMessageQueries * c_.hidden));
  ZERO_ASSIGN(parameters, kernel_upload<float>(ctx_, std::array{1e-6f, c_.epsilon}));
  storage_.push_back(std::move(parameters));
  const auto row = selecting ? attention_selected : 0u;
  // Grid y: one attention group followed by the message queries.
  ZERO_CHECK(batch_.add("depth_mix_pair", m_>=INKLING_EXPERT_PREFILL_BATCH?"fused_depth_pair_prefill":"fused_depth_pair",
      {m_, c_.hidden, attention_sources, message_sources, row + 1u},
      {m_, 1u + kMessageQueries, 1},
      {{0,*attention[0]},{1,*attention[1]},{2,*attention[2]},{3,*attention[3]},{4,*attention[4]},
       {5,*message[0]},{6,*message[1]},{7,*message[2]},{8,*message[3]},{9,*message[4]},
       {10,*attention_queries.payload},{11,*message_queries.payload},
       {12,*attention_output,true},{13,*message_output,true},{14,storage_.back()},{15,step_}}));
  return ModelDepthPair{attention_output, message_output};
}
}

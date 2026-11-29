#include "model_gpu.hpp"
#include "specialization_ids.hpp"
#include <bit>
#include <stdexcept>

namespace zero {
std::array<const Buffer*,4> ModelGpu::qkv_post(
    const Buffer& q, const Buffer& k, const Buffer& v, const Buffer& relative,
    ModelMatrix k_taps, ModelMatrix v_taps, ModelMatrix q_clip, ModelMatrix relative_clip,
    ModelState& state, uint32_t physical, const Buffer* k_dynamic, const Buffer* v_dynamic) {
  const auto& a=c_.attention.at(physical);
  const uint32_t kw=a.kv_heads*a.dim, qw=a.heads*a.dim, rw=a.heads*c_.relative;
  if (m_!=1 && m_!=INKLING_SMALL_VERIFY_BATCH && m_!=INKLING_PREFILL_BATCH &&
      m_!=INKLING_EXPERT_PREFILL_BATCH) throw std::invalid_argument("unsupported fused QKV batch");
  std::vector<uint32_t> packed{c_.taps,uint32_t(k_dynamic!=nullptr),uint32_t(v_dynamic!=nullptr),
    uint32_t(!a.sliding),std::bit_cast<uint32_t>(c_.epsilon),
    std::bit_cast<uint32_t>(c_.qk_clip),std::bit_cast<uint32_t>(c_.rel_clip),0u};
  auto append=[&](ModelMatrix matrix, uint32_t rows, uint32_t columns) {
    if (matrix.type!=GgufType::F32 || !matrix.payload || matrix.k!=columns || matrix.n!=rows ||
        matrix.payload->size()<size_t(rows)*columns*sizeof(float))
      throw std::invalid_argument("invalid fused QKV static matrix");
    const auto* data=matrix.payload->data<float>();
    for (size_t i=0; i<size_t(rows)*columns; ++i) packed.push_back(std::bit_cast<uint32_t>(data[i]));
  };
  // Pack immutable host-visible matrices once when recording. Projected dynamic
  // taps remain separate GPU buffers and are never read back by the host.
  append(k_taps,kw,c_.taps); append(v_taps,kw,c_.taps);
  append(q_clip,a.heads,a.dim); append(relative_clip,a.heads,c_.relative);
  storage_.push_back(kernel_upload<uint32_t>(ctx_,packed));
  const auto& params=storage_.back();
  const std::array out{&allocate(size_t(m_)*qw),&allocate(size_t(m_)*kw),
                       &allocate(size_t(m_)*kw),&allocate(size_t(m_)*rw)};
  // The five specialization fields use src/specialization_ids.hpp through
  // vk_pipeline.cpp; stream flags and tap count are in the packed SSBO header.
  batch_.add("qkv_post","fused_qkv_post",{m_,a.dim,a.heads,a.kv_heads,c_.relative},
    {2*a.heads+2*a.kv_heads,1,1},
    {{0,q},{1,k},{2,v},{3,relative},{4,state.convolution[0],true},{5,state.convolution[1],true},
     {6,*out[0],true},{7,*out[1],true},{8,*out[2],true},{9,*out[3],true},{10,step_},
     {11,k_dynamic?*k_dynamic:k},{12,v_dynamic?*v_dynamic:v},{13,params}});
  return out;
}
}

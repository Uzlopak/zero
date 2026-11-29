#include "model_gpu.hpp"
#include "specialization_ids.hpp"

namespace zero {
const Buffer& ModelGpu::control(const Buffer& input, const Buffer& messages, uint32_t branch,
                                  ModelMatrix down, ModelMatrix gain, ModelMatrix forget) {
  const auto& rank = allocate(size_t(m_)*c_.rank);
  batch_.add("loop_down","loop_down",{m_,c_.hidden,c_.rank,branch+1,0},{c_.rank,m_,1},
             {{0,input},{1,messages},{2,*down.payload},{3,rank,true}});
  const auto& y = allocate(size_t(m_)*c_.hidden);
  batch_.add("loop_gate","loop_gate",{m_,c_.hidden,c_.rank,branch+1,1},{(c_.hidden+7)/8,m_,1},
             {{0,rank},{1,*gain.payload},{2,*forget.payload},{3,input},{4,messages},{5,y,true}});
  return y;
}

const Buffer& ModelGpu::convolve(const Buffer& x, const Buffer& w, Buffer& state,
                                 uint32_t channels, uint32_t heads, const Buffer* dynamic) {
  const char* shader = m_ == INKLING_EXPERT_PREFILL_BATCH ? "shortconv_gqa_expert_prefill" : "shortconv_gqa";
  storage_.push_back(kernel_upload<uint32_t>(ctx_,std::array{0u,0u,0u,0u,0u,heads}));
  const auto& params = storage_.back();
  const auto& y = allocate(size_t(m_)*channels);
  batch_.add("shortconv",shader,{m_,channels,c_.taps,1,16},{(channels+127)/128,1,1},
             {{0,x},{1,w},{3,y,true},{4,state,true},{5,dynamic ? *dynamic : x},{10,step_},{11,params}});
  return y;
}

const Buffer& ModelGpu::attention(const Buffer& q, const Buffer& k, const Buffer& v,
                                  const Buffer& relative, const Buffer& bias, const Buffer& sink,
                                  ModelState& state, uint32_t physical) {
  const char* shader = m_ == INKLING_EXPERT_PREFILL_BATCH ? "shortconv_gqa_expert_prefill" : "shortconv_gqa";
  const auto& a = c_.attention[physical];
  const auto& p = state.position;
  const auto& y = allocate(size_t(m_) * a.heads * a.dim);
  if (a.dim == INKLING_GQA_HEAD_WIDTH && a.heads == INKLING_GQA_GROUP_HEADS * a.kv_heads) {
    const uint32_t chunks = p.data<uint32_t>()[5];
    const auto& scratch = allocate(size_t(m_) * a.heads * chunks * INKLING_GQA_PARTIAL_STRIDE);
    batch_.add("gqa_partials",shader,{m_,a.dim,a.heads,a.kv_heads,13},{a.kv_heads,m_,chunks},
               {{0,q},{1,k},{2,v},{4,state.keys},{5,state.values},{6,relative},{7,bias},{9,scratch,true},{10,step_},{11,p}});
    batch_.add("gqa_merge",shader,{m_,a.dim,a.heads,a.kv_heads,14},{a.heads,m_,1},
               {{3,y,true},{8,sink},{9,scratch},{10,step_},{11,p}});
  } else {
    batch_.add("gqa",shader,{m_,a.dim,a.heads,a.kv_heads,11},{a.heads,m_,1},
               {{0,q},{1,k},{2,v},{3,y,true},{4,state.keys},{5,state.values},
                {6,relative},{7,bias},{8,sink},{10,step_},{11,p}});
  }
  batch_.add("kv_append",shader,{m_,a.dim,a.heads,a.kv_heads,12},{(a.kv_heads*a.dim+127)/128,m_,1},
             {{1,k},{2,v},{4,state.keys,true},{5,state.values,true},{10,step_},{11,p}});
  return y;
}
}

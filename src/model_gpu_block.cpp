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


}

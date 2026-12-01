#include "model_gpu.hpp"
#include "specialization_ids.hpp"
#include "model_ring.hpp"

namespace zero {
Result<const Buffer*> ModelGpu::control(const Buffer& input, const Buffer& messages, uint32_t branch,
                                  ModelMatrix down, ModelMatrix gain, ModelMatrix forget) {
  ZERO_ASSIGN(rank_buffer, allocate(size_t(m_)*c_.rank));
  const auto& rank = *rank_buffer;
  ZERO_CHECK(batch_.add("loop_down","loop_down",{m_,c_.hidden,c_.rank,branch+1,0},{c_.rank,m_,1},
             {{0,input},{1,messages},{2,*down.payload},{3,rank,true}}));
  ZERO_ASSIGN(y_buffer, allocate(size_t(m_)*c_.hidden));
  const auto& y = *y_buffer;
  ZERO_CHECK(batch_.add("loop_gate","loop_gate",{m_,c_.hidden,c_.rank,branch+1,1},{(c_.hidden+7)/8,m_,1},
             {{0,rank},{1,*gain.payload},{2,*forget.payload},{3,input},{4,messages},{5,y,true}}));
  return &y;
}

Result<const Buffer*> ModelGpu::convolve(const Buffer& x, const Buffer& w, Buffer& state,
                                 uint32_t channels, uint32_t heads, const Buffer* dynamic) {
  ZERO_ASSIGN(frames,model_ring_frames(state,channels,c_.taps,m_));
  (void)frames;
  const char* shader = m_ >= INKLING_EXPERT_PREFILL_BATCH ? "shortconv_gqa_expert_prefill" : "shortconv_gqa";
  ZERO_ASSIGN(uploaded_buffer_1, kernel_upload<uint32_t>(ctx_,std::array{0u,0u,0u,0u,0u,heads}));
  storage_.push_back(std::move(uploaded_buffer_1));
  const auto& params = storage_.back();
  ZERO_ASSIGN(y_buffer, allocate(size_t(m_)*channels));
  const auto& y = *y_buffer;
  ZERO_CHECK(batch_.add("shortconv",shader,{m_,channels,c_.taps,1,16},{(channels+127)/128,1,1},
             {{0,x},{1,w},{3,y,true},{4,state,true},{5,dynamic ? *dynamic : x},{10,step_},{11,params}}));
  return &y;
}


}

#include "model_gpu.hpp"
#include "specialization_ids.hpp"
#include "model_ring.hpp"

namespace zero {
Result<const Buffer*> ModelGpu::control(const Buffer& input, const Buffer& messages, uint32_t branch,
                                  ModelMatrix down, ModelMatrix gain, ModelMatrix forget) {
  const uint64_t hidden=c_.hidden, rank_size=c_.rank;
  const uint64_t range=ctx_.properties().limits.maxStorageBufferRange;
  const auto valid_buffer=[&](const Buffer* b,uint64_t bytes) {
    return b && b->handle() && b->size()>=bytes && b->size()<=range;
  };
  if (!m_ || !hidden || hidden%4 || !rank_size || branch>=4 ||
      hidden*rank_size>range/sizeof(float) || hidden>range/(uint64_t(m_)*4*sizeof(float)))
    return failure("invalid loop control dimensions or storage range");
  const auto valid_gate=[&](ModelMatrix w) {
    return w.type==GgufType::F32 && w.k==rank_size && w.n==hidden &&
        valid_buffer(w.payload,hidden*rank_size*sizeof(float));
  };
  // Reject both gates before recording the rank producer or allocating outputs.
  if (!valid_gate(gain) || !valid_gate(forget) ||
      !valid_buffer(&input,uint64_t(m_)*hidden*sizeof(float)) ||
      !valid_buffer(&messages,uint64_t(m_)*4*hidden*sizeof(float)))
    return failure("invalid loop control input, messages, gain or forget matrix");
  ZERO_ASSIGN(rank_buffer, allocate(size_t(m_)*c_.rank));
  const auto& rank = *rank_buffer;
  ZERO_CHECK(record_loop_down(input,messages,branch,down,rank,false));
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

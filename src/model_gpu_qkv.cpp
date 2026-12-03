#include "model_gpu.hpp"
#include "specialization_ids.hpp"
#include "model_ring.hpp"
#include "model_prefill.hpp"
#include <bit>

namespace zero {
Result<std::array<const Buffer*,4>> ModelGpu::qkv_post(
    const Buffer& q, const Buffer& k, const Buffer& v, const Buffer& relative,
    ModelMatrix k_taps, ModelMatrix v_taps, ModelMatrix q_clip, ModelMatrix relative_clip,
    ModelState& state, uint32_t physical, const Buffer* k_dynamic, const Buffer* v_dynamic,
    bool consume_projections) {
  if (physical >= c_.attention.size()) return failure("invalid fused QKV physical layer");
  const auto& a=c_.attention[physical];
  const uint32_t kw=a.kv_heads*a.dim, qw=a.heads*a.dim, rw=a.heads*c_.relative;
  if (!model_batch_width(m_)) return failure("unsupported fused QKV batch");
  ZERO_ASSIGN(frames,model_ring_frames(state.convolution[0],kw,c_.taps,m_));
  ZERO_ASSIGN(value_frames,model_ring_frames(state.convolution[1],kw,c_.taps,m_));
  if (frames!=value_frames) return failure("QKV history rings have different capacities");
  const bool decode=m_==1 && a.dim==INKLING_GQA_HEAD_WIDTH && c_.relative==INKLING_QKV_POST_RELATIVE &&
      c_.taps==INKLING_QKV_POST_TAPS && ctx_.xmx_anv_accumulator_layout() &&
      ctx_.subgroup_support().max_workgroup_subgroups>=INKLING_GQA_HEAD_WIDTH/8 &&
      require_kernel_subgroup(ctx_.subgroup_support(),8,true).has_value();
  std::vector<uint32_t> packed{c_.taps,uint32_t(k_dynamic!=nullptr),uint32_t(v_dynamic!=nullptr),
    uint32_t(!a.sliding),std::bit_cast<uint32_t>(c_.epsilon),
    std::bit_cast<uint32_t>(c_.qk_clip),std::bit_cast<uint32_t>(c_.rel_clip),frames};
  auto append=[&](ModelMatrix matrix, uint32_t rows, uint32_t columns, bool transpose=false) -> Status {
    if (matrix.type!=GgufType::F32 || !matrix.payload || !matrix.payload->mapped() || matrix.k!=columns || matrix.n!=rows ||
        matrix.payload->size()<size_t(rows)*columns*sizeof(float))
      return failure("invalid fused QKV static matrix");
    const auto* data=matrix.payload->data<float>();
    if (transpose) {
      for (uint32_t tap=0;tap<columns;++tap)
        for (uint32_t channel=0;channel<rows;++channel)
          packed.push_back(std::bit_cast<uint32_t>(data[size_t(channel)*columns+tap]));
    } else {
      for (size_t i=0; i<size_t(rows)*columns; ++i) packed.push_back(std::bit_cast<uint32_t>(data[i]));
    }
    return {};
  };
  // Pack immutable host-visible matrices once when recording. Projected dynamic
  // taps remain separate GPU buffers and are never read back by the host.
  ZERO_CHECK(append(k_taps,kw,c_.taps,decode)); ZERO_CHECK(append(v_taps,kw,c_.taps,decode));
  ZERO_CHECK(append(q_clip,a.heads,a.dim)); ZERO_CHECK(append(relative_clip,a.heads,c_.relative));
  ZERO_ASSIGN(uploaded_buffer_1, kernel_upload<uint32_t>(ctx_,packed));
  storage_.push_back(std::move(uploaded_buffer_1));
  const auto& params=storage_.back();
  // Q and relative clipping each own one token/head. In single-token decode
  // each K/V lane also retains its raw projection through the history write.
  // Batched convolutions still need other tokens' raw K/V until all WGs finish.
  const std::array<const Buffer*,4> inputs{&q,&k,&v,&relative};
  const std::array widths{qw,kw,kw,rw};
  std::array<const Buffer*,4> out;
  for (size_t i=0; i<inputs.size(); ++i) {
    const size_t values=size_t(m_)*widths[i];
    if (inputs[i]->size()<values*sizeof(float)) return failure("QKV input is shorter than its head rows");
    if (consume_projections && (decode || i==0 || i==3)) out[i]=inputs[i];
    else {
      ZERO_ASSIGN(buffer,allocate(values));
      out[i]=buffer;
    }
  }
  // vk_pipeline.cpp shares the IDs from specialization_ids.hpp. Decode uses
  // the fixed relative width and specializes the actual ring modulus instead.
  constexpr uint32_t relative_per_group=INKLING_GQA_HEAD_WIDTH/INKLING_QKV_POST_RELATIVE;
  const uint32_t relative_groups=decode ? (a.heads+relative_per_group-1)/relative_per_group : a.heads;
  ZERO_CHECK(batch_.add("qkv_post",decode?"fused_qkv_post_decode":"fused_qkv_post",
    {m_,a.dim,a.heads,a.kv_heads,decode?frames:c_.relative},{a.heads+2*a.kv_heads+relative_groups,m_,1},
    {{0,q},{1,k},{2,v},{3,relative},{4,state.convolution[0],true},{5,state.convolution[1],true},
     {6,*out[0],true},{7,*out[1],true},{8,*out[2],true},{9,*out[3],true},{10,step_},
     {11,k_dynamic?*k_dynamic:k},{12,v_dynamic?*v_dynamic:v},{13,params}}));
  return out;
}
}

#include "model_gpu.hpp"
#include <algorithm>
#include <cstring>

namespace zero {
Result<std::array<const Buffer*,6>> ModelGpu::sliding_decode_projections(
    std::array<const Buffer*,3> input, ModelMatrix qkv, ModelMatrix gate, ModelMatrix sink,
    ModelMatrix relative, uint32_t q, uint32_t kv) {
  // The six outputs free two descriptor slots. Bind every Q8 payload directly
  // and pack only the relative scales and BF16 sink into the final slot.
  const size_t scale_bytes=size_t(relative.k)*relative.n/16;
  const size_t sink_bytes=size_t(sink.k)*sink.n*2;
  if (!relative.scales->mapped() || !sink.payload->mapped())
    return failure("sliding decode projection auxiliary weights must be mapped");
  ZERO_ASSIGN(pack,kernel_buffer(ctx_,scale_bytes+sink_bytes));
  std::memcpy(pack.mapped(),relative.scales->mapped(),scale_bytes);
  std::memcpy(pack.data<uint8_t>()+scale_bytes,sink.payload->mapped(),sink_bytes);
  storage_.push_back(std::move(pack));
  const auto& aux=storage_.back();
  const std::array rows{q,kv,kv,gate.n,sink.n,relative.n};
  std::array<const Buffer*,6> out{};
  uint32_t groups=0;
  for (size_t i=0;i<rows.size();++i) {
    ZERO_ASSIGN(y,allocate(rows[i])); out[i]=y;
    groups+=rows[i]/INKLING_ATTENTION_PROJECTION_ROWS;
  }
  ZERO_CHECK(batch_.add("attention_projections","fused_attention_proj_sliding_decode",{1,qkv.k,q,kv,0},{groups,1,1},
      {{0,*input[0]},{1,*input[1]},{2,*input[2]},{3,*qkv.payload},{4,*qkv.scales},
       {5,*gate.payload},{6,*gate.scales},{7,*out[0],true},{8,*out[1],true},{9,*out[2],true},
       {10,step_},{11,*out[3],true},{12,*out[4],true},{13,*out[5],true},{14,*relative.payload},{15,aux}}));
  return out;
}

Result<std::array<const Buffer*,8>> ModelGpu::full_attention_projections(std::array<const Buffer*,3> input,
    ModelMatrix qkv, ModelMatrix gate, ModelMatrix sink, ModelMatrix relative, uint32_t q,
    uint32_t kv, ModelMatrix key, ModelMatrix value, ModelAttentionWeightCache* cache) {
  std::array<const Buffer*,8> out{};
  const auto k=c_.hidden;
  // This Arc 140T kernel specializes the Q8/BF16 layout used in full-attention layers.
  const bool fused_decode=m_==1 && k==2304 && q==3072 && kv==1024 && gate.n==q && sink.n==24 &&
      relative.n==384 && key.n==32 && value.n==32 && qkv.type==GgufType::Q8_0 &&
      gate.type==GgufType::Q8_0 && relative.type==GgufType::Q8_0 && sink.type==GgufType::BF16 &&
      key.type==GgufType::BF16 && value.type==GgufType::BF16 && key.payload && value.payload &&
      key.payload->mapped() && value.payload->mapped() && ctx_.xmx_anv_accumulator_layout() &&
      require_kernel_subgroup(ctx_.subgroup_support(),8,true).has_value();
  if (!fused_decode) {
    ZERO_ASSIGN(six,attention_projections(input,qkv,gate,sink,relative,q,kv,
        cache?DecodeProjectionWeights::reuse_immutable:DecodeProjectionWeights::snapshot,cache));
    std::ranges::copy(six,out.begin());
    ZERO_ASSIGN(kt,dense("key_dynamic_taps",*input[1],key));
    ZERO_ASSIGN(vt,dense("value_dynamic_taps",*input[2],value));
    out[6]=kt;
    out[7]=vt;
    return out;
  }

  if (qkv.n!=q+2*kv || std::ranges::any_of(input,[k](const Buffer* x){return !x || x->size()<k*sizeof(float);}))
    return failure("invalid decode projection input or QKV shape");
  for (const auto& w : {qkv,gate,relative,sink,key,value})
    ZERO_CHECK(validate_attention_matrix(w,k));

  // The QKV and gate payloads bind directly. Only the small auxiliary tensors
  // share binding 6, in the shader's fixed order. No packing occurs on replay.
  const std::array pieces{gate.scales,relative.scales,relative.payload,sink.payload,key.payload,value.payload};
  const std::array<size_t,6> sizes{size_t(k)*gate.n/16,size_t(k)*relative.n/16,size_t(k)*relative.n,
      size_t(k)*sink.n*2,size_t(k)*key.n*2,size_t(k)*value.n*2};
  size_t bytes=0;
  for (size_t i=0;i<pieces.size();++i) {
    if (!pieces[i]->mapped()) return failure("decode projection auxiliary weights must be mapped");
    bytes+=sizes[i];
  }
  ZERO_ASSIGN(pack,kernel_buffer(ctx_,bytes));
  auto* dst=pack.data<uint8_t>();
  for (size_t i=0;i<pieces.size();++i) {
    std::memcpy(dst,pieces[i]->mapped(),sizes[i]);
    dst+=sizes[i];
  }
  storage_.push_back(std::move(pack));
  const auto& aux=storage_.back();
  const std::array rows{q,kv,kv,gate.n,sink.n,relative.n,key.n,value.n};
  uint32_t groups=0;
  for (size_t i=0;i<rows.size();++i) {
    ZERO_ASSIGN(y,allocate(rows[i])); out[i]=y;
    groups+=rows[i]/INKLING_ATTENTION_PROJECTION_ROWS;
  }
  ZERO_CHECK(batch_.add("attention_projections","fused_attention_proj_decode",{1,k,q,kv,0},{groups,1,1},
      {{0,*input[0]},{1,*input[1]},{2,*input[2]},{3,*qkv.payload},{4,*qkv.scales},{5,*gate.payload},{6,aux},
       {7,*out[0],true},{8,*out[1],true},{9,*out[2],true},{10,step_},{11,*out[3],true},{12,*out[4],true},
       {13,*out[5],true},{14,*out[6],true},{15,*out[7],true}}));
  return out;
}
}

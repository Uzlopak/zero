#include "speculation/verify.hpp"
#include "layers/attn.hpp"

namespace zero {
Status Qwen4ZeVerify::joint_attn(ZeBatch& batch,const std::string& p,const ZeBuffer& qn,const ZeBuffer& kn,
    const ZeBuffer& index_qn,const ZeBuffer& index_kn) {
  const uint32_t d=c_.head_dim,heads=c_.heads,kv=c_.kv_heads,nseg=qwen4_attn_segments;
  const uint32_t iw=qwen4_qsa_width,iq=qwen4_qsa_heads*iw,blocks=c_.indexer_top_k/c_.pool,cells=qwen4_qsa_row(blocks);
  const auto u=ZeArg::u32;
  for(auto& s:segments_) {
    ZERO_ASSIGN(keys,s.weights->cache(p+"keys"));ZERO_ASSIGN(values,s.weights->cache(p+"values"));
    ZERO_ASSIGN(raw,s.weights->cache(p+"index_keys"));ZERO_ASSIGN(pooled,s.weights->cache(p+"index_pooled"));
    const auto at=[&](const char* name,size_t row){return ZeArg(*buffers_.at(name),size_t(s.first)*row*4);};
    const auto add=[&](const char* name,std::array<uint32_t,3> grid,std::initializer_list<ZeArg> args,bool wait=true) {
      return batch.add(name,kernels_.at(name).kernel,grid,{128,1,1},args,wait);
    };
    ZERO_CHECK(add("attn_prep",{heads+kv,s.count,1},{at("qg",2*d*heads),qn,kn,at("q",d*heads),at("k",d*kv),
      at("v",d*kv),*keys,*values,s.step,u(heads),u(kv),u(d),u(c_.rope_dims)},false));
    ZERO_CHECK(add("qsa_keys",{s.count,1,1},{at("index_q",iq),at("index_k",iw),*raw,*pooled,index_qn,index_kn,
      s.step,u(c_.rope_dims),u(blocks)}));
    const ZeArg per_row(step_,size_t(s.first+1)*16);
    batch.set_gate(&s.sparse);
    ZERO_CHECK(add("qsa_score",{qwen4_qsa_groups(stride_),1,s.count},{at("index_q",iq),*pooled,at("scores",stride_),
      per_row,u(blocks),u(stride_)}));
    ZERO_CHECK(add("qsa_select",{s.count,1,1},{at("scores",stride_),at("cells",cells),per_row,u(blocks),u(stride_),u(cells)}));
    ZERO_CHECK(add("attn_qsa",{kv,s.count,nseg},{at("q",d*heads),at("partials",size_t(heads)*nseg*(d+2)),
      *keys,*values,at("cells",cells),u(cells),u(kv)}));
    batch.set_gate(&s.dense);
    ZERO_CHECK(add("attn_g8",{kv,s.count,nseg},{at("q",d*heads),at("partials",size_t(heads)*nseg*(d+2)),
      *keys,*values,per_row,u(kv)}));
    batch.set_gate(nullptr);
  }
  return {};
}
}

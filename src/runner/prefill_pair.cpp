#include "layers/attn_policy.hpp"
#include "runner/prefill.hpp"

namespace zero {
// Projections and packing use absolute rows in the joint tile. Cache positions,
// rotary coordinates and visible keys are local to the owning sequence.
Status Qwen4ZePrefill::pair_attention(ZeBatch& batch,const std::string& p,const ZeBuffer& qn,const ZeBuffer& kn,
                                      const ZeBuffer& index_qn,const ZeBuffer& index_kn) {
  const uint32_t d=c_.head_dim,heads=c_.heads,kv=c_.kv_heads,blocks=c_.indexer_top_k/c_.pool;
  const uint32_t iw=qwen4_qsa_width,iq=qwen4_qsa_heads*iw,cells=qwen4_qsa_row(blocks);
  const auto u=ZeArg::u32;
  const auto buf=[&](const char* name)->const ZeBuffer& { return *buffers_.at(name); };
  const auto add=[&](const char* name,std::array<uint32_t,3> grid,std::initializer_list<ZeArg> args,
                     bool wait=true) {
    return batch.add(name,kernels_.at(name).kernel,grid,{128,1,1},args,wait);
  };
  for (uint32_t slot:{0u,1u}) {
    auto& owner=slot?*pair_.peer:w_;
    const uint32_t first=slot?pair_.split:0,count=slot?width-first:pair_.split;
    const auto at=[&](const char* name,uint32_t columns) {return ZeArg(buf(name),size_t(first)*columns*4);};
    ZERO_ASSIGN(keys,owner.cache(p+"keys"));
    ZERO_ASSIGN(values,owner.cache(p+"values"));
    ZERO_ASSIGN(raw,owner.cache(p+"index_keys"));
    ZERO_ASSIGN(pooled,owner.cache(p+"index_pooled"));
    const ZeArg header(step_,(width+2+slot)*16),steps(step_,(first+1)*16);
    ZERO_CHECK(add("attn_prep",{heads+kv,count,1}, {at("qg",heads*2*d),qn,kn,buf("q"),at("k",kv*d),
        at("v",kv*d),*keys,*values,header,u(heads),u(kv),u(d),u(c_.rope_dims)},false));
    ZERO_CHECK(add("qsa_keys",{count,1,1},{at("index_q",iq),at("index_k",iw),*raw,*pooled,index_qn,index_kn,
        header,u(c_.rope_dims),u(blocks)}));
    batch.set_gate(&*sparse_gate_);
    if (qsa_pair_)
      ZERO_CHECK(add("qsa_score",{8,1,(count+1)/2},{at("index_q",iq),*pooled,buf("scores"),
          steps,u(blocks),u(stride_),u(count)}));
    else
      ZERO_CHECK(add("qsa_score",{qwen4_qsa_groups(stride_),1,count},{at("index_q",iq),*pooled,buf("scores"),
          steps,u(blocks),u(stride_)}));
    ZERO_CHECK(add("qsa_select",{count,1,1},{buf("scores"),buf("cells"),steps,u(blocks),u(stride_),u(cells)}));
    for (uint32_t row=0;row<count;row+=qwen4_attn_slice) {
      const auto n=std::min(qwen4_attn_slice,count-row);
      const ZeArg query(buf("q"),size_t(row)*heads*d*4);
      batch.set_gate(&*sparse_gate_);
      ZERO_CHECK(add("attn_qsa",{kv,n,qwen4_attn_segments},{query,buf("partials"),*keys,*values,
          ZeArg(buf("cells"),size_t(row)*cells*4),u(cells),u(kv)}));
      batch.set_gate(&*dense_gate_);
      ZERO_CHECK(add("attn_g8",{kv,n,qwen4_attn_segments},{query,buf("partials"),*keys,*values,
          ZeArg(step_,(first+row+1)*16),u(kv)}));
      batch.set_gate(nullptr);
      ZERO_CHECK(batch.add("attn_merge_q16_compact",kernels_.at("attn_merge_q16_compact").kernel,
          {heads,n,1},{64,1,1},{buf("partials"),ZeArg(buf("qg"),size_t(first+row)*heads*2*d*4),
          buf("wide16"),u(projection_width(width)),u(heads),u(first+row),dense_gate_->args}));
    }
  }
  return {};
}
}

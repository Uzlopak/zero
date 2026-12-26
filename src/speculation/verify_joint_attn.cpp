#include "speculation/verify.hpp"
#include "layers/attn.hpp"

namespace zero {
Status Qwen4ZeVerify::joint_attn(ZeBatch& batch,const std::string& p,const ZeBuffer& qn,const ZeBuffer& kn,
    const ZeBuffer& index_qn,const ZeBuffer& index_kn) {
  const uint32_t d=c_.head_dim,heads=c_.heads,kv=c_.kv_heads,nseg=qwen4_attn_segments;
  const uint32_t iw=qwen4_qsa_width,iq=qwen4_qsa_heads*iw,blocks=c_.indexer_top_k/c_.pool,cells=qwen4_qsa_row(blocks);
  const auto u=ZeArg::u32;
  // With NVFP4 KV, sharing a stage barrier across mixed-position sequences
  // intermittently corrupts attention on Arc 140T (qwen4_cache_ttft --stress).
  const bool separate=kernels_.at("attn_prep").kernel.info().name=="attn_prep_nvfp4";
  const auto add=[&](const char* name,std::array<uint32_t,3> grid,std::initializer_list<ZeArg> args,bool wait) {
    return batch.add(name,kernels_.at(name).kernel,grid,{128,1,1},args,separate || wait);
  };
  // A segment opens exactly one attention gate, so the two paths can share their output.
  struct Cache { const ZeBuffer *keys,*values,*pooled; };
  std::array<Cache,max_width> caches{};
  std::array<std::optional<KvBinding>,max_width> split{};
  const auto at=[&](const Segment& s,const char* name,size_t row){
    return ZeArg(*buffers_.at(name),size_t(s.first)*row*4);
  };
  for(auto& s:segments_) {
    ZERO_ASSIGN(keys,s.weights->cache(p+"keys"));
    ZERO_ASSIGN(values,s.weights->cache(p+"values"));
    ZERO_ASSIGN(raw,s.weights->cache(p+"index_keys"));
    ZERO_ASSIGN(pooled,s.weights->cache(p+"index_pooled"));
    caches[s.first]={keys,values,pooled};
    if (s.weights->prefix()) {
      ZERO_ASSIGN(binding,s.weights->bind_prefix(batch,p,*keys,*values,kv));
      split[s.first]=binding;
      ZERO_CHECK(binding.append(batch,s.count,c_.rope_dims,at(s,"qg",2*d*heads),qn,kn,at(s,"q",d*heads),
          at(s,"k",d*kv),at(s,"v",d*kv),s.step,true));
    } else ZERO_CHECK(add("attn_prep",{heads+kv,s.count,1},{at(s,"qg",2*d*heads),qn,kn,at(s,"q",d*heads),at(s,"k",d*kv),
      at(s,"v",d*kv),*keys,*values,s.step,u(heads),u(kv),u(d),u(c_.rope_dims)},false));
    ZERO_CHECK(add("qsa_keys",{s.count,1,1},{at(s,"index_q",iq),at(s,"index_k",iw),*raw,*pooled,index_qn,index_kn,
      s.step,u(c_.rope_dims),u(blocks)},s.first+s.count==width));
  }
  for(auto& s:segments_) {
    batch.set_gate(&s.sparse);
    ZERO_CHECK(add("qsa_score",{qwen4_qsa_groups(stride_),1,s.count},{at(s,"index_q",iq),*caches[s.first].pooled,
      at(s,"scores",stride_),ZeArg(step_,size_t(s.first+1)*16),u(blocks),u(stride_)},s.first+s.count==width));
  }
  for(auto& s:segments_) {
    batch.set_gate(&s.sparse);
    ZERO_CHECK(add("qsa_select",{s.count,1,1},{at(s,"scores",stride_),at(s,"cells",cells),
      ZeArg(step_,size_t(s.first+1)*16),u(blocks),u(stride_),u(cells)},s.first+s.count==width));
  }
  for(auto& s:segments_) {
    const auto& cache=caches[s.first];
    const auto q=at(s,"q",d*heads),partials=at(s,"partials",size_t(heads)*nseg*(d+2));
    if (const auto& binding=split[s.first]) {
      batch.set_gate(&s.sparse);
      ZERO_CHECK(binding->attend(batch,s.count,nseg,q,partials,at(s,"cells",cells),cells));
      batch.set_gate(&s.dense);
      ZERO_CHECK(binding->attend(batch,s.count,nseg,q,partials,ZeArg(step_,size_t(s.first+1)*16),0));
      continue;
    }
    batch.set_gate(&s.sparse);
    ZERO_CHECK(add("attn_qsa",{kv,s.count,nseg},{q,partials,*cache.keys,*cache.values,at(s,"cells",cells),u(cells),u(kv)},false));
    batch.set_gate(&s.dense);
    ZERO_CHECK(add("attn_g8",{kv,s.count,nseg},{q,partials,*cache.keys,*cache.values,
      ZeArg(step_,size_t(s.first+1)*16),u(kv)},s.first+s.count==width));
  }
  batch.set_gate(nullptr);
  return {};
}
}

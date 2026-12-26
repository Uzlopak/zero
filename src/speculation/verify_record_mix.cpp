// The token mixers of one layer of the verify trunk: the delta net of a recurrent layer, or sparse attention.
#include "speculation/verify.hpp"
#include "speculation/gdn_pending.hpp"
#include "layers/attn.hpp"

namespace zero {
Status Qwen4ZeVerify::record_delta_net(ZeBatch& batch, uint32_t i) {
  const auto p="blk."+std::to_string(i)+".";
  const uint32_t m=width, hidden=c_.hidden;
  const auto u=ZeArg::u32;
  const ZeArg run(step_,0);
  const auto add=[&](const char* kernel, std::array<uint32_t,3> grid, std::initializer_list<ZeArg> args,
                     bool wait=true) { return dispatch(batch,kernel,grid,args,wait); };
  const auto q8=[&](const char* name, const ZeArg& x, const ZeArg& words, const ZeArg& scales, const ZeArg& y,
                    uint32_t k, uint32_t n, bool wait=true) { return project(batch,name,x,words,scales,y,k,n,wait); };
  const uint32_t state=c_.state_size, vh=c_.value_heads, kh=c_.key_heads, heads=2*kh+vh;
  const uint32_t channels=heads*state, inner=c_.inner;
  ZERO_ASSIGN(qkv,w_.interleaved(p+"attn_qkv_gate.weight",channels+inner,hidden));
  ZERO_ASSIGN(rates,w_.q8_tiled(p+"ssm_beta_alpha.weight",2*vh,hidden));
  ZERO_ASSIGN(out,w_.q8_tiled(p+"ssm_out.weight",hidden,inner));
  ZERO_ASSIGN(conv,w_.plain(p+"ssm_conv1d.weight",GgufType::F32,channels,c_.conv_taps));
  ZERO_ASSIGN(dt,w_.plain(p+"ssm_dt.bias",GgufType::F32,1,vh));
  ZERO_ASSIGN(a,w_.plain(p+"ssm_a",GgufType::F32,1,vh));
  ZERO_ASSIGN(norm,w_.plain(p+"ssm_norm.weight",GgufType::F32,1,state));
  // Only a deferred history needs its input after the layer.
  const bool direct=kernels_.contains("gdn_prefill");
  const ZeBuffer *input=nullptr, *mixed=&buffer("conv"), *alpha=&buffer("alpha");
  if (direct) input=&buffer("qkv");
  else { ZERO_ASSIGN(kept,scratch(p+"qkv",size_t(m)*channels)); input=kept; }
  // The beta and alpha halves apart, and the projection and its gate into separate buffers, as the kernels
  // after them want.
  ZERO_CHECK(q8("gdn_beta",buffer("mixed"),*rates.words,*rates.scales,buffer("beta"),hidden,vh,false));
  ZERO_CHECK(q8("gdn_alpha",buffer("mixed"),ZeArg(*rates.words,size_t(vh)*hidden),
      ZeArg(*rates.scales,size_t(vh)*hidden/16),*alpha,hidden,vh,false));
  ZERO_CHECK(add("dense_q5k_gdn_verify",{(channels+inner+15)/16,1,1},{buffer("mixed"),*qkv,*input,buffer("z"),u(hidden),
      u(channels+inner),u(channels),u(m)}));
  if (!segments_.empty()) {
    ZERO_CHECK(joint_gdn(batch,p,*input,*mixed,*alpha,*conv,*dt,*a));
  } else {
    ZERO_ASSIGN(history,w_.state(p+"history",size_t(channels)*(c_.conv_taps-1)*4));
    ZERO_ASSIGN(memory,w_.state(p+"memory",size_t(vh)*state*state*4));
    ZERO_CHECK(add("conv",{heads,1,1},{*input,*conv,*mixed,*history,run,u(heads),u(2*kh),u(direct?0:2)}));
    if (direct) {
      ZERO_CHECK(add("gdn_prefill",{state/128,vh,1},
          {*mixed,*dt,*a,buffer("delta"),*memory,*alpha,buffer("beta"),run}));
    } else ZERO_CHECK(defer_gdn(batch,p,*input,*mixed,*alpha,*history,*memory,*dt,*a));
  }
  ZERO_CHECK(add("gdn_out_sigmoid",{(vh+15)/16,m,1},{buffer("delta"),*norm,buffer("z"),buffer("gated"),run,u(vh)}));
  return q8("gdn_proj",buffer("gated"),*out.words,*out.scales,buffer("block"),inner,hidden);
}

Status Qwen4ZeVerify::record_attention(ZeBatch& batch, uint32_t i) {
  const auto p="blk."+std::to_string(i)+".";
  const uint32_t m=width, hidden=c_.hidden;
  const auto u=ZeArg::u32;
  const ZeArg run(step_,0);
  const auto add=[&](const char* kernel, std::array<uint32_t,3> grid, std::initializer_list<ZeArg> args,
                     bool wait=true) { return dispatch(batch,kernel,grid,args,wait); };
  const auto q8=[&](const char* name, const ZeArg& x, const ZeArg& words, const ZeArg& scales, const ZeArg& y,
                    uint32_t k, uint32_t n, bool wait=true) { return project(batch,name,x,words,scales,y,k,n,wait); };
  const uint32_t d=c_.head_dim, heads=c_.heads, kv=c_.kv_heads, segments=qwen4_attn_segments;
  ZERO_ASSIGN(wq,w_.q8_tiled(p+"attn_q.weight",2*d*heads,hidden));
  ZERO_ASSIGN(wk,w_.q8_tiled(p+"attn_k.weight",d*kv,hidden));
  ZERO_ASSIGN(wv,w_.q8_tiled(p+"attn_v.weight",d*kv,hidden));
  ZERO_ASSIGN(wo,w_.q8_tiled(p+"attn_output.weight",hidden,d*heads));
  ZERO_ASSIGN(qn,w_.plain(p+"attn_q_norm.weight",GgufType::F32,1,d));
  ZERO_ASSIGN(kn,w_.plain(p+"attn_k_norm.weight",GgufType::F32,1,d));
  ZERO_ASSIGN(keys,w_.cache(p+"keys"));
  ZERO_ASSIGN(values,w_.cache(p+"values"));
  // The indexer as decode records it (Qwen4ZeAttn): its projections with dense_bf16_verify (dense_bf16_decode per token), its keys, the
  // sparse path behind sparse_gate_ and attn_g8 behind dense_gate_.
  const uint32_t iw=qwen4_qsa_width, iq=qwen4_qsa_heads*iw, blocks=c_.indexer_top_k/c_.pool;
  ZERO_ASSIGN(index_q,w_.plain(p+"indexer.q_proj.weight",GgufType::BF16,iq,hidden));
  ZERO_ASSIGN(index_k,w_.plain(p+"indexer.k_proj.weight",GgufType::BF16,iw,hidden));
  ZERO_ASSIGN(index_qn,w_.plain(p+"indexer.q_norm.weight",GgufType::F32,1,iw));
  ZERO_ASSIGN(index_kn,w_.plain(p+"indexer.k_norm.weight",GgufType::F32,1,iw));
  ZERO_ASSIGN(raw,w_.cache(p+"index_keys"));
  ZERO_ASSIGN(pooled,w_.cache(p+"index_pooled"));
  ZERO_CHECK(q8("attn_qg",buffer("mixed"),*wq.words,*wq.scales,buffer("qg"),hidden,2*d*heads,false));
  ZERO_CHECK(q8("attn_k",buffer("mixed"),*wk.words,*wk.scales,buffer("k"),hidden,d*kv,false));
  ZERO_CHECK(q8("attn_v",buffer("mixed"),*wv.words,*wv.scales,buffer("v"),hidden,d*kv,false));
  ZERO_CHECK(add("dense_bf16_verify",{iw/32,1,1},{buffer("mixed"),*index_k,buffer("index_k"),u(hidden),u(iw),u(m)},false));
  batch.set_gate(&*sparse_gate_);
  ZERO_CHECK(add("dense_bf16_verify",{iq/32,1,1},{buffer("mixed"),*index_q,buffer("index_q"),u(hidden),u(iq),u(m)}));
  batch.set_gate(nullptr);
  if(!segments_.empty())ZERO_CHECK(joint_attn(batch,p,*qn,*kn,*index_qn,*index_kn));
  else {
  ZERO_CHECK(add("attn_prep",{heads+kv,m,1},{buffer("qg"),*qn,*kn,buffer("q"),buffer("k"),buffer("v"),*keys,*values,
      run,u(heads),u(kv),u(d),u(c_.rope_dims)},false));
  ZERO_CHECK(add("qsa_keys",{m,1,1},{buffer("index_q"),buffer("index_k"),*raw,*pooled,*index_qn,*index_kn,run,
      u(c_.rope_dims),u(blocks)}));
  // Each token attends to the cache up to its own position, or to the cells it selected; grid z is the token,
  // whose step entry follows the run's.
  const uint32_t cells=qwen4_qsa_row(blocks);
  batch.set_gate(&*sparse_gate_);
  ZERO_CHECK(add("qsa_score",{qwen4_qsa_groups(stride_),1,m},{buffer("index_q"),*pooled,buffer("scores"),
      ZeArg(step_,16),u(blocks),u(stride_)}));
  ZERO_CHECK(add("qsa_select",{m,1,1},{buffer("scores"),buffer("cells"),ZeArg(step_,16),u(blocks),u(stride_),
      u(cells)}));
  ZERO_CHECK(add("attn_qsa",{kv,m,segments},{buffer("q"),buffer("partials"),*keys,*values,buffer("cells"),u(cells),
      u(kv)}));
  batch.set_gate(&*dense_gate_);
  ZERO_CHECK(add("attn_g8",{kv,m,segments},{buffer("q"),buffer("partials"),*keys,*values,ZeArg(step_,16),u(kv)}));
  batch.set_gate(nullptr);
  }
  ZERO_CHECK(add("attn_merge",{heads,m,1},{buffer("partials"),buffer("qg"),buffer("attended"),run,u(heads),u(d),
      u(segments)}));
  return q8("attn_out",buffer("attended"),*wo.words,*wo.scales,buffer("block"),d*heads,hidden);
}

// Both projection layouts defer the same recurrent updates: the history is written by commit(), the memory by the
// sequence's next pass.
Status Qwen4ZeVerify::defer_gdn(ZeBatch& batch,const std::string& p,const ZeBuffer& input,const ZeBuffer& mixed,
    const ZeBuffer& alpha,const ZeBuffer& history,const ZeBuffer& memory,const ZeBuffer& dt,const ZeBuffer& a) {
  const uint32_t channels=(2*c_.key_heads+c_.value_heads)*c_.state_size;
  ZERO_CHECK(pending_->record(batch,p,{&dt,&a,&memory},{mixed,*buffers_.at("delta"),alpha,*buffers_.at("beta"),step_}));
  return commit_->add("conv_commit",kernels_.at("conv_commit").kernel,{(channels+127)/128,1,1},{128,1,1},
      {input,history,commit_step_,ZeArg::u32(channels)},false);
}
}

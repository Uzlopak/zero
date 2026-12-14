#include "layers/attn.hpp"

namespace zero {
Status Qwen4ZeAttn::record_cache(ZeBatch& batch,const Qwen4ZeAttnShape& s,const ZeBuffer& x,
    const Weights& w,const Cache& cache,const Scratch& t,const Qsa& a,const ZeBuffer& step,uint32_t tokens) const {
  constexpr uint32_t width=256,index=qwen4_qsa_width;
  if(!s.kv_heads || s.heads!=8*s.kv_heads || !s.rope_dims || s.rope_dims%2 || s.rope_dims>width ||
      !s.hidden || s.hidden%64 || !a.blocks || !a.stride || !tokens || tokens>16 ||
      (tokens>1 && (!w.k.q5k || !w.v.q5k))) return failure("Qwen4: unsupported cache preparation shape");
  const auto u=ZeArg::u32;
  const auto project=[&](const char* name,const Matrix& matrix,const ZeBuffer& out) {
    const uint32_t n=width*s.kv_heads;
    if(tokens>1) return batch.add(name,kernel(tokens>8?q5k_m16:q5k_m),{(n+15)/16,1,1},{128,1,1},
        {x,matrix.words,out,out,u(s.hidden),u(n),u(n),u(tokens)},false);
    if(matrix.q5k) return batch.add(name,kernel(q5k),{(n+15)/16,1,1},{128,1,1},
        {x,matrix.words,out,u(s.hidden),u(n)},false);
    return batch.add(name,kernel(dense),{(n+15)/16,1,1},{128,1,1},
        {x,matrix.words,matrix.scales,out,u(s.hidden),u(n)},false);
  };
  ZERO_CHECK(project("mtp_k",w.k,t.k));
  ZERO_CHECK(project("mtp_v",w.v,t.v));
  ZERO_CHECK(batch.add("mtp_index_k",kernel(tokens>8?bf16_m16:bf16_m),{index/32,1,1},{128,1,1},
      {x,a.k_proj,a.k,u(s.hidden),u(index),u(tokens)}));
  // Zero query heads selects only attn_prep's KV groups. UINT32_MAX skips indexer queries while
  // retaining identical raw/pooled keys. The ignored query buffers are never consumed here.
  ZERO_CHECK(batch.add("mtp_kv",kernel(prep),{s.kv_heads,tokens,1},{128,1,1},
      {t.qg,ZeArg(w.q_norm).reads(0),w.k_norm,t.q,t.k,t.v,cache.keys,cache.values,step,u(0),u(s.kv_heads),u(width),
       u(s.rope_dims)},false));
  return batch.add("mtp_index_keys",kernel(keys),{tokens,1,1},{128,1,1},
      {a.q,a.k,a.keys,a.pooled,ZeArg(a.q_norm).reads(0),a.k_norm,step,u(s.rope_dims),u(UINT32_MAX)});
}

Result<Qwen4ZeAttn> Qwen4ZeAttn::create(ZeContext& context, const std::string& directory, bool nvfp4) {
  // In Kernel order.
  std::vector<Qwen4ZeKernel> kernels;
  for (const char* name:{"dense_proj_q8","attn_prep","attn_g8","attn_merge","dense_q5k","ple_bf16","qsa_keys","qsa_score",
       "qsa_select","attn_qsa","dense_q5k_m8","ple_bf16_m","dense_q5k_m16","ple_bf16_m16"}) {
    ZERO_ASSIGN(loaded,Qwen4ZeKernel::load(context,directory,qwen4_kv_kernel(name,nvfp4).c_str()));
    kernels.push_back(std::move(loaded));
  }
  return Qwen4ZeAttn(std::move(kernels));
}

Status Qwen4ZeAttn::record(ZeBatch& batch, const Qwen4ZeAttnShape& s, const ZeBuffer& x, const ZeBuffer& y,
                           const Weights& w, const Cache& cache, const Scratch& t, const Qsa& a,
                           const ZeBuffer& step) const {
  constexpr uint32_t width=256, index=qwen4_qsa_width, queries=qwen4_qsa_heads*qwen4_qsa_width;
  if (!s.kv_heads || s.heads!=8*s.kv_heads || !s.rope_dims || s.rope_dims%2 || s.rope_dims>width || s.hidden%64 ||
      !a.blocks || !a.stride || bool(a.dense)!=bool(a.sparse))
    return failure("Qwen4: unsupported attention shape");
  const auto u=ZeArg::u32;
  const auto project=[&](const char* name, const ZeBuffer& in, const Matrix& m, const ZeBuffer& out, uint32_t k,
                       uint32_t n, bool wait=true) {
    // dense_q5k: sixteen rows per group, one subgroup of 8 each.
    if (m.q5k)
      return batch.add(name,kernel(q5k),{(n+15)/16,1,1},{128,1,1},{in,m.words,out,u(k),u(n)},wait);
    return batch.add(name,kernel(Kernel::dense),{(n+15)/16,1,1},{128,1,1},{in,m.words,m.scales,out,u(k),u(n)},wait);
  };
  // Only with gates: without, the batch's own gate (a draft chain's) stays set.
  const auto gate=[&](ZeGate* g) { if (a.sparse) batch.set_gate(g); };
  // A dispatch that fails behind a gate must not leave the batch gated.
  struct Ungate {
    ZeBatch* batch;
    ~Ungate() { if (batch) batch->set_gate(nullptr); }
  } const ungate{a.sparse?&batch:nullptr};
  // The projections of the layer input run side by side, one barrier after them; ple_bf16 takes 32 rows a group.
  ZERO_CHECK(project("attn_qg",x,w.q,t.qg,s.hidden,2*width*s.heads,false));
  ZERO_CHECK(project("attn_k",x,w.k,t.k,s.hidden,width*s.kv_heads,false));
  ZERO_CHECK(project("attn_v",x,w.v,t.v,s.hidden,width*s.kv_heads,false));
  ZERO_CHECK(batch.add("qsa_k",kernel(bf16),{index/32,1,1},{128,1,1},{x,a.k_proj,a.k,u(s.hidden),u(index)},false));
  gate(a.sparse);
  ZERO_CHECK(batch.add("qsa_q",kernel(bf16),{queries/32,1,1},{128,1,1},{x,a.q_proj,a.q,u(s.hidden),u(queries)}));
  gate(nullptr);
  ZERO_CHECK(batch.add("attn_prep",kernel(prep),{s.heads+s.kv_heads,1,1},{128,1,1},
      {t.qg,w.q_norm,w.k_norm,t.q,t.k,t.v,cache.keys,cache.values,step,u(s.heads),u(s.kv_heads),u(width),
       u(s.rope_dims)},false));
  ZERO_CHECK(batch.add("qsa_keys",kernel(keys),{1,1,1},{128,1,1},
      {a.q,a.k,a.keys,a.pooled,a.q_norm,a.k_norm,step,u(s.rope_dims),u(a.blocks)}));
  gate(a.sparse);
  ZERO_CHECK(batch.add("qsa_score",kernel(score),{qwen4_qsa_groups(a.stride),1,1},{128,1,1},
      {a.q,a.pooled,a.scores,step,u(a.blocks),u(a.stride)}));
  ZERO_CHECK(batch.add("qsa_select",kernel(select),{1,1,1},{128,1,1},
      {a.scores,a.cells,step,u(a.blocks),u(a.stride),u(qwen4_qsa_row(a.blocks))}));
  ZERO_CHECK(batch.add("attention",kernel(sparse),{s.kv_heads,1,qwen4_attn_segments},{128,1,1},
      {t.q,t.partials,cache.keys,cache.values,a.cells,u(qwen4_qsa_row(a.blocks)),u(s.kv_heads)}));
  if (a.dense) {
    gate(a.dense);
    ZERO_CHECK(batch.add("attention",kernel(attend),{s.kv_heads,1,qwen4_attn_segments},{128,1,1},
        {t.q,t.partials,cache.keys,cache.values,step,u(s.kv_heads)}));
    gate(nullptr);
  }
  ZERO_CHECK(batch.add("attn_merge",kernel(merge),{s.heads,1,1},{128,1,1},
      {t.partials,t.qg,t.out,step,u(s.heads),u(width),u(qwen4_attn_segments)}));
  return project("attn_out",t.out,w.out,y,width*s.heads,s.hidden);
}
}

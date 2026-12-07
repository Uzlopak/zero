#include "qwen4_ze_attn.hpp"

namespace zero {
Result<Qwen4ZeAttn> Qwen4ZeAttn::create(ZeContext& context, const std::string& directory) {
  ZERO_ASSIGN(dense,Qwen4ZeKernel::load(context,directory,"dense_proj_q8"));
  ZERO_ASSIGN(prep,Qwen4ZeKernel::load(context,directory,"attn_prep"));
  ZERO_ASSIGN(attend,Qwen4ZeKernel::load(context,directory,"attn_g8"));
  ZERO_ASSIGN(merge,Qwen4ZeKernel::load(context,directory,"attn_merge"));
  ZERO_ASSIGN(q5k,Qwen4ZeKernel::load(context,directory,"dense_q5k"));
  return Qwen4ZeAttn(std::move(dense),std::move(prep),std::move(attend),std::move(merge),std::move(q5k));
}

Status Qwen4ZeAttn::record(ZeBatch& batch, const Qwen4ZeAttnShape& s, const ZeBuffer& x, const ZeBuffer& y,
                           const Weights& w, const Cache& cache, const Scratch& t, const ZeBuffer& step) const {
  constexpr uint32_t width=256;
  if (!s.kv_heads || s.heads!=8*s.kv_heads || s.rope_dims>width || s.hidden%32)
    return failure("Qwen4: unsupported attention shape");
  const auto dense=[&](const char* name, const ZeBuffer& in, const Matrix& m, const ZeBuffer& out, uint32_t k,
                       uint32_t n, bool wait=true) {
    // dense_q5k: sixteen rows per group, one subgroup of 8 each.
    if (m.q5k)
      return batch.add(name,q5k_.kernel,{(n+15)/16,1,1},{128,1,1},{in,m.words,out,ZeArg::u32(k),ZeArg::u32(n)},wait);
    return batch.add(name,dense_.kernel,{(n+15)/16,1,1},{128,1,1},
        {in,m.words,m.scales,out,ZeArg::u32(k),ZeArg::u32(n)},wait);
  };
  // The three projections of the layer input run side by side, one barrier after them.
  ZERO_CHECK(dense("attn_qg",x,w.q,t.qg,s.hidden,2*width*s.heads,false));
  ZERO_CHECK(dense("attn_k",x,w.k,t.k,s.hidden,width*s.kv_heads,false));
  ZERO_CHECK(dense("attn_v",x,w.v,t.v,s.hidden,width*s.kv_heads));
  ZERO_CHECK(batch.add("attn_prep",prep_.kernel,{s.heads+s.kv_heads,1,1},{128,1,1},
      {t.qg,w.q_norm,w.k_norm,t.q,t.k,t.v,cache.keys,cache.values,step,ZeArg::u32(s.heads),
       ZeArg::u32(s.kv_heads),ZeArg::u32(width),ZeArg::u32(s.rope_dims)}));
  ZERO_CHECK(batch.add("attention",attend_.kernel,{s.kv_heads,qwen4_attn_segments,1},{128,1,1},
      {t.q,t.partials,cache.keys,cache.values,step,ZeArg::u32(s.kv_heads)}));
  ZERO_CHECK(batch.add("attn_merge",merge_.kernel,{s.heads,1,1},{128,1,1},
      {t.partials,t.qg,t.out,step,ZeArg::u32(s.heads),ZeArg::u32(width),ZeArg::u32(qwen4_attn_segments)}));
  return dense("attn_out",t.out,w.out,y,width*s.heads,s.hidden);
}
}

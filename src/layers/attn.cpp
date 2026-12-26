#include "layers/attn.hpp"

namespace zero {
namespace {
constexpr uint32_t width=256, index_width=qwen4_qsa_width, queries=qwen4_qsa_heads*qwen4_qsa_width;
constexpr std::array<uint32_t,3> group{128,1,1};
using Format=Qwen4ZeMatrix::Format;

// dense_q5k reads its input in blocks of 256; dense_proj_q8 in blocks of 32.
bool takes(const Qwen4ZeMatrix& m, uint32_t inputs) {
  return m.format()==Format::q8 || (m.format()==Format::q5k && inputs%256==0);
}
}

Result<Qwen4ZeAttn> Qwen4ZeAttn::create(ZeContext& context, const std::string& directory, bool nvfp4) {
  constexpr const char* names[]={"dense_proj_q8","attn_prep","attn_g8","attn_merge","dense_q5k","dense_bf16_decode",
      "qsa_keys","qsa_score","qsa_select","attn_qsa","dense_q5k_m8","dense_bf16_verify"};  // by Kernel
  static_assert(std::size(names)==count);
  std::vector<std::string> formatted;
  for (const char* name:names) formatted.push_back(qwen4_kv_kernel(name,nvfp4));
  std::vector<const char*> chosen;
  for (const std::string& name:formatted) chosen.push_back(name.c_str());
  ZERO_ASSIGN(kernels,qwen4_load_kernels(context,directory,chosen));
  return Qwen4ZeAttn(std::move(kernels),nvfp4);
}

Status Qwen4ZeAttn::project(ZeBatch& batch, const char* name, const ZeBuffer& x, const Qwen4ZeMatrix& m,
    const ZeBuffer& y, uint32_t inputs, uint32_t rows, bool wait) const {
  const auto u=ZeArg::u32;
  const std::array<uint32_t,3> groups{(rows+15)/16,1,1};
  if (m.format()==Format::q5k)
    return batch.add(name,kernel(q5k),groups,group,{x,m.words(),y,u(inputs),u(rows)},wait);
  return batch.add(name,kernel(q8),groups,group,{x,m.words(),*m.scales(),y,u(inputs),u(rows)},wait);
}

Status Qwen4ZeAttn::record_cache(ZeBatch& batch,const Qwen4ZeAttnShape& s,const ZeBuffer& x,
    const Weights& w,const Cache& cache,const Scratch& t,const Qsa& a,const ZeBuffer& step,uint32_t tokens) const {
  if (!s.kv_heads || s.kv_heads>256 || s.heads!=8*s.kv_heads || !s.rope_dims || s.rope_dims%2 ||
      s.rope_dims>width || !s.hidden || s.hidden%64 || !a.blocks || !a.stride || !tokens || tokens>cache_tile ||
      !takes(w.k,s.hidden) || !takes(w.v,s.hidden) ||
      (tokens>1 && (w.k.format()!=Format::q5k || w.v.format()!=Format::q5k)))
    return failure("Qwen4: unsupported cache preparation shape");
  const uint64_t h=s.hidden, rows=uint64_t(width)*s.kv_heads;
  const uint64_t cached=qwen4_ze_bytes(s.kv_heads,qwen4_kv_row_bytes(nvfp4_));
  ZERO_CHECK(w.k.holds("attention","k",rows,h));
  ZERO_CHECK(w.v.holds("attention","v",rows,h));
  ZERO_CHECK(qwen4_ze_need("attention",{
      {"x",x,qwen4_ze_bytes(h,tokens,4)},{"k norm",w.k_norm,width*4},
      {"k",t.k,qwen4_ze_bytes(rows,tokens,4)},{"v",t.v,qwen4_ze_bytes(rows,tokens,4)},
      {"cache keys",cache.keys,cached},{"cache values",cache.values,cached},
      {"indexer k projection",a.k_proj,qwen4_ze_bytes(index_width,h,2)},
      {"indexer k norm",a.k_norm,index_width*4},{"indexer key",a.k,qwen4_ze_bytes(index_width,tokens,4)},
      {"indexer keys",a.keys,index_width*4},
      {"indexer pooled keys",a.pooled,index_width*qwen4_qsa_pooled_bytes(nvfp4_)},{"step",step,16}}));
  const auto u=ZeArg::u32;
  const uint32_t n=width*s.kv_heads;
  const auto prepare=[&](const char* name,const Qwen4ZeMatrix& matrix,const ZeBuffer& out) {
    if (tokens==1) return project(batch,name,x,matrix,out,s.hidden,n,false);
    return batch.add(name,kernel(q5k_m8),{(n+15)/16,1,1},group,
        {x,matrix.words(),out,out,u(s.hidden),u(n),u(n),u(tokens)},false);
  };
  ZERO_CHECK(prepare("mtp_k",w.k,t.k));
  ZERO_CHECK(prepare("mtp_v",w.v,t.v));
  ZERO_CHECK(batch.add("mtp_index_k",kernel(bf16_m8),{index_width/32,1,1},group,
      {x,a.k_proj,a.k,u(s.hidden),u(index_width),u(tokens)}));
  // Zero query heads selects only attn_prep's KV groups. UINT32_MAX skips indexer queries while
  // retaining identical raw/pooled keys. The ignored query buffers are never consumed here.
  ZERO_CHECK(batch.add("mtp_kv",kernel(Kernel::prep),{s.kv_heads,tokens,1},group,
      {t.qg,ZeArg(w.q_norm).reads(0),w.k_norm,t.q,t.k,t.v,cache.keys,cache.values,step,u(0),u(s.kv_heads),u(width),
       u(s.rope_dims)},false));
  return batch.add("mtp_index_keys",kernel(Kernel::keys),{tokens,1,1},group,
      {a.q,a.k,a.keys,a.pooled,ZeArg(a.q_norm).reads(0),a.k_norm,step,u(s.rope_dims),u(UINT32_MAX)});
}

Status Qwen4ZeAttn::record(ZeBatch& batch, const Qwen4ZeAttnShape& s, const ZeBuffer& x, const ZeBuffer& y,
                           const Weights& w, const Cache& cache, const Scratch& t, const Qsa& a,
                           const ZeBuffer& step) const {
  if (!s.kv_heads || s.kv_heads>256 || s.heads!=8*s.kv_heads || !s.rope_dims || s.rope_dims%2 ||
      s.rope_dims>width || !s.hidden || s.hidden%64 || !takes(w.q,s.hidden) || !takes(w.k,s.hidden) ||
      !takes(w.v,s.hidden) || !takes(w.out,width*s.heads) || !a.blocks || !a.stride ||
      bool(a.dense)!=bool(a.sparse))
    return failure("Qwen4: unsupported attention shape");
  const uint64_t h=s.hidden, qg_rows=uint64_t(2)*width*s.heads, kv_rows=uint64_t(width)*s.kv_heads,
      q_rows=uint64_t(width)*s.heads;
  const uint64_t cached=qwen4_ze_bytes(s.kv_heads,qwen4_kv_row_bytes(nvfp4_));
  ZERO_CHECK(w.q.holds("attention","q",qg_rows,h));
  ZERO_CHECK(w.k.holds("attention","k",kv_rows,h));
  ZERO_CHECK(w.v.holds("attention","v",kv_rows,h));
  ZERO_CHECK(w.out.holds("attention","output matrix",h,q_rows));
  ZERO_CHECK(qwen4_ze_need("attention",{
      {"x",x,h*4},{"y",y,h*4},{"q norm",w.q_norm,width*4},{"k norm",w.k_norm,width*4},
      {"cache keys",cache.keys,cached},{"cache values",cache.values,cached},
      {"qg",t.qg,qg_rows*4},{"k",t.k,kv_rows*4},{"v",t.v,kv_rows*4},{"q",t.q,q_rows*4},
      {"partials",t.partials,qwen4_ze_bytes(s.heads,qwen4_attn_segments,(width+2)*4)},{"out",t.out,q_rows*4},
      {"indexer q projection",a.q_proj,qwen4_ze_bytes(queries,h,2)},
      {"indexer k projection",a.k_proj,qwen4_ze_bytes(index_width,h,2)},
      {"indexer q norm",a.q_norm,index_width*4},{"indexer k norm",a.k_norm,index_width*4},
      {"indexer keys",a.keys,index_width*4},
      {"indexer pooled keys",a.pooled,index_width*qwen4_qsa_pooled_bytes(nvfp4_)},
      {"indexer query",a.q,queries*4},{"indexer key",a.k,index_width*4},
      {"scores",a.scores,qwen4_ze_bytes(a.stride,4)},
      {"cells",a.cells,qwen4_ze_bytes(uint64_t(a.blocks)+1,qwen4_qsa_block*4)},{"step",step,16}}));
  const auto u=ZeArg::u32;
  // Only with gates: without, the batch's own gate (a draft chain's) stays set.
  const auto gate=[&](ZeGate* g) { if (a.sparse) batch.set_gate(g); };
  // A dispatch that fails behind a gate must not leave the batch gated.
  struct Ungate {
    ZeBatch* batch;
    ~Ungate() { if (batch) batch->set_gate(nullptr); }
  } const ungate{a.sparse?&batch:nullptr};
  // The projections of the layer input run side by side, one barrier after them; dense_bf16_decode takes 32 rows a group.
  ZERO_CHECK(project(batch,"attn_qg",x,w.q,t.qg,s.hidden,2*width*s.heads,false));
  ZERO_CHECK(project(batch,"attn_k",x,w.k,t.k,s.hidden,width*s.kv_heads,false));
  ZERO_CHECK(project(batch,"attn_v",x,w.v,t.v,s.hidden,width*s.kv_heads,false));
  ZERO_CHECK(batch.add("qsa_k",kernel(bf16),{index_width/32,1,1},group,
      {x,a.k_proj,a.k,u(s.hidden),u(index_width)},false));
  gate(a.sparse);
  ZERO_CHECK(batch.add("qsa_q",kernel(bf16),{queries/32,1,1},group,{x,a.q_proj,a.q,u(s.hidden),u(queries)}));
  gate(nullptr);
  ZERO_CHECK(batch.add("attn_prep",kernel(prep),{s.heads+s.kv_heads,1,1},group,
      {t.qg,w.q_norm,w.k_norm,t.q,t.k,t.v,cache.keys,cache.values,step,u(s.heads),u(s.kv_heads),u(width),
       u(s.rope_dims)},false));
  ZERO_CHECK(batch.add("qsa_keys",kernel(keys),{1,1,1},group,
      {a.q,a.k,a.keys,a.pooled,a.q_norm,a.k_norm,step,u(s.rope_dims),u(a.blocks)}));
  gate(a.sparse);
  ZERO_CHECK(batch.add("qsa_score",kernel(score),{qwen4_qsa_groups(a.stride),1,1},group,
      {a.q,a.pooled,a.scores,step,u(a.blocks),u(a.stride)}));
  ZERO_CHECK(batch.add("qsa_select",kernel(select),{1,1,1},group,
      {a.scores,a.cells,step,u(a.blocks),u(a.stride),u(qwen4_qsa_row(a.blocks))}));
  ZERO_CHECK(batch.add("attention",kernel(qsa),{s.kv_heads,1,qwen4_attn_segments},group,
      {t.q,t.partials,cache.keys,cache.values,a.cells,u(qwen4_qsa_row(a.blocks)),u(s.kv_heads)}));
  if (a.dense) {
    gate(a.dense);
    ZERO_CHECK(batch.add("attention",kernel(grid),{s.kv_heads,1,qwen4_attn_segments},group,
        {t.q,t.partials,cache.keys,cache.values,step,u(s.kv_heads)}));
    gate(nullptr);
  }
  ZERO_CHECK(batch.add("attn_merge",kernel(merge),{s.heads,1,1},group,
      {t.partials,t.qg,t.out,step,u(s.heads),u(width),u(qwen4_attn_segments)}));
  return project(batch,"attn_out",t.out,w.out,y,width*s.heads,s.hidden,true);
}
}

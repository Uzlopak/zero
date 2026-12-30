// Dflash2Ze's dispatch sequences: the block pass (recorded once, following the position word) and ingest.
#include "dflash2/ze.hpp"

namespace zero {
namespace {
struct Ops {
  ZeBatch& batch;
  std::map<std::string,Qwen4ZeKernel>& kernels;
  uint32_t rows;
  static ZeArg u(uint32_t v) { return ZeArg::u32(v); }
  // y[t][n] = W[n][k] x[t][k] over `rows` rows, BF16 W.
  Status project(const ZeBuffer& x, const ZeBuffer& w, const ZeBuffer& y, uint32_t k, uint32_t n) {
    // Over eight rows into a wide output (the fused taps at ingest) a thread takes four output rows instead of two: up to
    // 1.45x there, slower with narrow outputs.
    const bool many=rows>8 && n>=2048;
    const char* name=many ? "dflash2_bf16_prefill" : "dflash2_bf16";
    // Token tiles go fastest, so that neighbouring groups share the weights in the cache. A group of either kernel writes
    // two blocks of 16 columns.
    if (n%32) return failure("DFlash2 GPU: a projection writes a multiple of 32 columns",ErrorCode::unsupported);
    return batch.add(name,kernels.at(name).kernel,{(rows+7)/8,n/32,1},{many ? 128u : 256u,1,1},{x,w,y,u(rows),u(k),u(n)});
  }
  Status norm(const ZeBuffer& x, const ZeBuffer& w, const ZeBuffer& y, uint32_t width) {
    return batch.add("hc_norm",kernels.at("hc_norm").kernel,{rows,1,1},{32,1,1},
        {x,w,y,u(width),ZeArg::f32(1e-6f),u(1)});
  }
  Status conv(const ZeBuffer& x, const ZeBuffer& dynamic, const ZeBuffer& base, const ZeBuffer& y, uint32_t side) {
    return batch.add("dflash2_conv_ze",kernels.at("dflash2_conv_ze").kernel,{2048/128,rows,1},{128,1,1},
        {x,dynamic,base,y,u(2048),u(2),u(16),u(side)});
  }
  Status heads(const ZeBuffer& x, const ZeBuffer& weight, const ZeBuffer& position, uint32_t count, float epsilon, float theta) {
    // Two heads a group, 16 elements a thread: the count is even (16 q heads, 2 k and v heads).
    return batch.add("dflash2_heads_ze",kernels.at("dflash2_heads_ze").kernel,{count/2,rows,1},{256,1,1},
        {x,weight,position,u(count),ZeArg::f32(epsilon),ZeArg::f32(theta)});
  }
  Status add(const ZeBuffer& a, const ZeBuffer& b, const ZeBuffer& c, uint32_t count) {
    return batch.add("add",kernels.at("add").kernel,{count/128,1,1},{128,1,1},{a,b,c});
  }
};
}

Status Dflash2Ze::record_block(ZeBatch& batch) {
  const auto& c=config_;
  Ops o{batch,kernels_,c.block};
  const auto w=[&](const char* name)->const ZeBuffer& { return *work_.at(name); };
  const uint32_t h=c.hidden, rows=c.block;
  const float theta=float(c.rope_theta);
  const ZeBuffer* cur=work_.at("x0");
  const ZeBuffer* other=work_.at("x1");
  for (const auto& l:layers_) {
    ZERO_CHECK(o.norm(*cur,*l.input_norm,w("normed"),h));
    ZERO_CHECK(o.project(w("normed"),*l.attention_projection,w("dyn"),h,512));
    ZERO_CHECK(o.conv(w("normed"),w("dyn"),*l.attention_base,w("prepared"),0));
    ZERO_CHECK(o.project(w("prepared"),*l.q,w("q"),h,h));
    ZERO_CHECK(o.project(w("prepared"),*l.k,w("k"),h,256));
    ZERO_CHECK(o.project(w("prepared"),*l.v,w("v"),h,256));
    ZERO_CHECK(o.heads(w("q"),*l.q_norm,block_step_,c.heads,c.epsilon,theta));
    ZERO_CHECK(o.heads(w("k"),*l.k_norm,block_step_,c.kv_heads,c.epsilon,theta));
    ZERO_CHECK(batch.add("dflash2_attn_ze",kernels_.at("dflash2_attn_ze").kernel,{c.heads,rows,1},{128,1,1},
        {w("q"),w("k"),w("v"),*l.ring_k,*l.ring_v,w("attended"),block_step_,Ops::u(c.heads),Ops::u(c.kv_heads),
         Ops::u(c.window),Ops::u(ring_rows_),Ops::u(c.causal?1:0),Ops::u(rows)}));
    ZERO_CHECK(o.project(w("attended"),*l.o,w("o"),h,h));
    ZERO_CHECK(o.conv(w("o"),w("dyn"),*l.attention_base,w("attn_out"),1));
    ZERO_CHECK(o.add(*cur,w("attn_out"),w("hres"),rows*h));
    ZERO_CHECK(o.norm(w("hres"),*l.post_norm,w("ffn_in"),h));
    ZERO_CHECK(o.project(w("ffn_in"),*l.mlp_projection,w("ffn_dyn"),h,512));
    ZERO_CHECK(o.conv(w("ffn_in"),w("ffn_dyn"),*l.mlp_base,w("ffn_prepared"),0));
    ZERO_CHECK(o.project(w("ffn_prepared"),*l.gate,w("gate"),h,c.ff));
    ZERO_CHECK(o.project(w("ffn_prepared"),*l.up,w("up"),h,c.ff));
    ZERO_CHECK(batch.add("swiglu",kernels_.at("swiglu").kernel,{(rows*c.ff/4+127)/128,1,1},{128,1,1},
        {w("gate"),w("up"),w("act"),block_step_,Ops::u(c.ff)}));
    ZERO_CHECK(o.project(w("act"),*l.down,w("down"),c.ff,h));
    ZERO_CHECK(o.conv(w("down"),w("ffn_dyn"),*l.mlp_base,w("ffn_out"),1));
    ZERO_CHECK(o.add(w("hres"),w("ffn_out"),*other,rows*h));
    std::swap(cur,other);
  }
  return o.norm(*cur,*norm_,*output_,h);
}

Result<ZeBatch*> Dflash2Ze::ingest_batch(uint32_t rows) {
  if (const auto found=ingests_.find(rows);found!=ingests_.end()) return &found->second;
  const auto& c=config_;
  // The projection and norm of the taps, then five dispatches a layer.
  ZERO_ASSIGN(batch,ZeBatch::create(context_,5*c.layers+2));
  Ops o{batch,kernels_,rows};
  const auto w=[&](const char* name)->const ZeBuffer& { return *work_.at(name); };
  const uint32_t h=c.hidden, wide=h*uint32_t(c.targets.size()), kv=c.kv_heads*c.head_dim;
  const float theta=float(c.rope_theta);
  ZERO_CHECK(o.project(*ingest_taps_,*fc_,w("i_ctx"),wide,h));
  ZERO_CHECK(o.norm(w("i_ctx"),*hidden_norm_,w("i_normed"),h));
  const auto store=[&](const ZeBuffer& source, const ZeBuffer& ring) {
    return batch.add("tap_copy",kernels_.at("tap_copy").kernel,{kv/128,rows,1},{128,1,1},
        {source,ring,ingest_step_,Ops::u(kv),Ops::u(ring_rows_),Ops::u(1),Ops::u(0)});
  };
  for (const auto& l:layers_) {
    ZERO_CHECK(o.project(w("i_normed"),*l.k,w("i_k"),h,kv));
    ZERO_CHECK(o.project(w("i_normed"),*l.v,w("i_v"),h,kv));
    ZERO_CHECK(o.heads(w("i_k"),*l.k_norm,ingest_step_,c.kv_heads,c.epsilon,theta));
    ZERO_CHECK(store(w("i_k"),*l.ring_k));
    ZERO_CHECK(store(w("i_v"),*l.ring_v));
  }
  ZERO_CHECK(batch.prepare());
  return &ingests_.emplace(rows,std::move(batch)).first->second;
}

Status Dflash2Ze::ingest(const ZeBuffer& taps, uint32_t rows, uint32_t start) {
  const auto& c=config_;
  if (!rows || rows>ingest_rows) return failure("DFlash2 GPU: ingest takes 1 to "+std::to_string(ingest_rows)+" rows");
  const size_t bytes=size_t(rows)*c.targets.size()*c.hidden*4;
  if (taps.size()<bytes) return failure("DFlash2 GPU: taps too short");
  ingest_step_.data<uint32_t>()[0]=start;
  ingest_step_.data<uint32_t>()[1]=rows;
  ZERO_ASSIGN(batch,ingest_batch(rows));
  ZERO_CHECK(context_.copy(ingest_taps_->mapped(),taps.mapped(),bytes));
  return run_timed(*batch,"dflash ingest ");
}
}

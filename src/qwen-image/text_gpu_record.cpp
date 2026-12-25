// The dispatches of the embedding and of one layer.
#include "qwen-image/text_gpu_state.hpp"
#include <algorithm>

namespace zero::qwen_image {
Status TextGpu::State::record() {
  const TextConfig& c=weights->config;
  const uint32_t hidden=c.hidden, ffn=c.ffn, t=tokens, m16=(t+15)/16*16;
  const uint32_t key_tiles=(t+15)/16*2, query_tiles=(t+7)/8, kv=c.kv_heads*c.head_dim;
  ZERO_CHECK(embed_run->add("text_embed",loaded[embed].kernel,{t,hidden/32,1},{8,1,1},
      {ids,*table,*x,ZeArg::u32(hidden)}));
  for (size_t set=0;set<sets.size();++set) ZERO_CHECK(record_layer(set));
  return {};
}

Status TextGpu::State::record_layer(size_t set) {
  const TextConfig& c=weights->config;
  const uint32_t hidden=c.hidden, ffn=c.ffn, t=tokens, m16=(t+15)/16*16;
  const uint32_t key_tiles=(t+15)/16*2, query_tiles=(t+7)/8, kv=c.kv_heads*c.head_dim;
  const Weights& w=sets[set];
  ZeBatch& b=*layer_run[set];
  auto row_op=[&](const ZeBuffer& from, const ZeBuffer& p, ZeBuffer& to, uint32_t mode) {
    return b.add("dit_rows",loaded[rows].kernel,{t,1,1},{8,1,1},
        {from,p,to,ZeArg::u32(t),ZeArg::u32(hidden),ZeArg::u32(mode),ZeArg::u32(0)});
  };
  auto quantize=[&](const ZeBuffer& from, uint32_t k, uint32_t stride, bool swiglu) {
    return b.add("text_pack",loaded[pack].kernel,{m16,k/32,1},{8,1,1},
        {from,*words,ZeArg::u32(t),ZeArg::u32(k),ZeArg::u32(stride),ZeArg::u32(swiglu)});
  };
  // A group of text_gemm reads its 64 tokens' activations (128 k bytes) for every 32 output rows. The grid's x is the token
  // block and goes by fastest, so the blocks are taken `pass` at a time: all output rows for those, then the next.
  auto project=[&](const ZeBuffer& matrix, ZeBuffer& to, uint32_t k, uint32_t n) {
    const uint32_t blocks=(t+63)/64, pass=uint32_t(std::clamp<size_t>(pass_bytes/(size_t(128)*k),1,blocks));
    return b.add("text_gemm",loaded[gemm].kernel,{pass,n/32,(blocks+pass-1)/pass},{16,1,1},
        {*words,matrix,to,ZeArg::u32(t),ZeArg::u32(k),ZeArg::u32(n),ZeArg::u32(pass)});
  };
  constexpr uint32_t rms=9, add=10;  // dit_rows modes
  ZERO_CHECK(row_op(*x,*w.attn_norm,*normed,rms));
  ZERO_CHECK(quantize(*normed,hidden,hidden,false));
  ZERO_CHECK(project(*w.q,*wide,hidden,c.heads*c.head_dim));
  ZERO_CHECK(project(*w.k,*keys,hidden,kv));
  ZERO_CHECK(project(*w.v,*values,hidden,kv));
  ZERO_CHECK(b.add("text_qkv",loaded[qkv].kernel,{t,c.heads,1},{8,1,1},
      {*wide,*keys,*values,*w.q_norm,*w.k_norm,*operand_q,*operand_k,*operand_v,ZeArg::u32(c.heads*c.head_dim),
       ZeArg::u32(kv),ZeArg::u32(c.kv_heads),ZeArg::u32(query_tiles),ZeArg::u32(key_tiles),ZeArg::f32(5e6f),positions}));
  // Causal attention over one key source.
  ZERO_CHECK(b.add("dit_attn",loaded[attention].kernel,{query_tiles,c.heads,1},{8,1,1},
      {*operand_q,*operand_k,*operand_v,*operand_k,*operand_v,*mixed,ZeArg::u32(c.heads*c.head_dim),ZeArg::u32(t),
       ZeArg::u32(query_tiles),ZeArg::u32(t),ZeArg::u32(key_tiles),ZeArg::u32(0),ZeArg::u32(key_tiles),ZeArg::u32(1),
       ZeArg::u32(c.heads/c.kv_heads)}));
  ZERO_CHECK(quantize(*mixed,c.heads*c.head_dim,c.heads*c.head_dim,false));
  ZERO_CHECK(project(*w.o,*normed,c.heads*c.head_dim,hidden));
  ZERO_CHECK(row_op(*normed,*normed,*x,add));
  ZERO_CHECK(row_op(*x,*w.ffn_norm,*normed,rms));
  ZERO_CHECK(quantize(*normed,hidden,hidden,false));
  // gate and up are one weight of twice the rows, so each token's row is [gate, up].
  ZERO_CHECK(project(*w.up,*wide,hidden,2*ffn));
  ZERO_CHECK(quantize(*wide,ffn,2*ffn,true));
  ZERO_CHECK(project(*w.down,*normed,ffn,hidden));
  return row_op(*normed,*normed,*x,add);
}
}

#include "qwen-image/binder.hpp"
#include "qwen-image/text_config.hpp"

namespace zero::qwen_image {
Result<TextWeights> load_text(std::span<const GgufTensor> tensors, std::span<const uint8_t> file) {
  Binder binder(tensors,file,"");
  TextWeights w;
  TextConfig& c=w.config;
  ZERO_ASSIGN(embedding,binder.bind("token_embd.weight",0,0));
  w.embedding=embedding;
  c.hidden=embedding.columns;
  c.vocabulary=embedding.rows;
  ZERO_ASSIGN(q_norm,binder.bind("blk.0.attn_q_norm.weight",1,0));
  c.head_dim=q_norm.columns;
  ZERO_ASSIGN(q,binder.bind("blk.0.attn_q.weight",0,c.hidden));
  ZERO_ASSIGN(k,binder.bind("blk.0.attn_k.weight",0,c.hidden));
  ZERO_ASSIGN(up,binder.bind("blk.0.ffn_up.weight",0,c.hidden));
  if (c.head_dim%2 || q.rows%c.head_dim || k.rows%c.head_dim || q.rows%k.rows)
    return failure("Qwen-Image text encoder: unsupported head layout",ErrorCode::unsupported);
  c.heads=q.rows/c.head_dim;
  c.kv_heads=k.rows/c.head_dim;
  c.ffn=up.rows;
  while (binder.has("blk."+std::to_string(c.layers)+".attn_q.weight")) ++c.layers;
  w.blocks.resize(c.layers);
  for (uint32_t i=0;i<c.layers;++i) {
    const std::string name="blk."+std::to_string(i)+".";
    const uint32_t attention=c.heads*c.head_dim, keys=c.kv_heads*c.head_dim;
    ZERO_ASSIGN(attn_norm,binder.bind(name+"attn_norm.weight",1,c.hidden));
    ZERO_ASSIGN(bq,binder.bind(name+"attn_q.weight",attention,c.hidden));
    ZERO_ASSIGN(bk,binder.bind(name+"attn_k.weight",keys,c.hidden));
    ZERO_ASSIGN(bv,binder.bind(name+"attn_v.weight",keys,c.hidden));
    ZERO_ASSIGN(output,binder.bind(name+"attn_output.weight",c.hidden,attention));
    ZERO_ASSIGN(nq,binder.bind(name+"attn_q_norm.weight",1,c.head_dim));
    ZERO_ASSIGN(nk,binder.bind(name+"attn_k_norm.weight",1,c.head_dim));
    ZERO_ASSIGN(ffn_norm,binder.bind(name+"ffn_norm.weight",1,c.hidden));
    ZERO_ASSIGN(gate,binder.bind(name+"ffn_gate.weight",c.ffn,c.hidden));
    ZERO_ASSIGN(bu,binder.bind(name+"ffn_up.weight",c.ffn,c.hidden));
    ZERO_ASSIGN(down,binder.bind(name+"ffn_down.weight",c.hidden,c.ffn));
    w.blocks[i]={attn_norm,bq,bk,bv,output,nq,nk,ffn_norm,gate,bu,down};
  }
  return w;
}
}

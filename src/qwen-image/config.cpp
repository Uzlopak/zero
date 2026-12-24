#include "qwen-image/binder.hpp"
#include "qwen-image/config.hpp"
#include <string>

namespace zero::qwen_image {
Result<DitWeights> load_dit(std::span<const GgufTensor> tensors, std::span<const uint8_t> file) {
  Binder binder(tensors,file,"model.diffusion_model.");
  DitWeights w;
  DitConfig& c=w.config;
  ZERO_ASSIGN(img_in,binder.bind("img_in.weight",0,0));
  w.img_in=img_in;
  c.hidden=img_in.rows;
  c.latent_channels=img_in.columns;
  ZERO_ASSIGN(norm_q,binder.bind("transformer_blocks.0.attn.norm_q.weight",1,0));
  c.head_dim=norm_q.columns;
  // The axis split is head_dim/8 and twice 7 head_dim/16: 16/56/56 at 128.
  if (c.head_dim%16 || c.hidden%c.head_dim)
    return failure("Qwen-Image DiT: unsupported head width",ErrorCode::unsupported);
  c.heads=c.hidden/c.head_dim;
  c.axes={c.head_dim/8,c.head_dim/16*7,c.head_dim/16*7};
  if (binder.has("transformer_blocks.0.img_mlp.proj.weight"))
    return failure("Qwen-Image DiT: split MLP weights are unsupported",ErrorCode::unsupported);
  ZERO_ASSIGN(gate_up,binder.bind("transformer_blocks.0.img_mlp.gate_up.weight",0,c.hidden));
  if (gate_up.rows%2) return failure("Qwen-Image DiT: odd gate_up width",ErrorCode::validation);
  c.ffn=gate_up.rows/2;
  ZERO_ASSIGN(text_in,binder.bind("txt_in.in_layer.weight",c.hidden,0));
  w.text_in=text_in;
  c.context=text_in.columns;
  ZERO_ASSIGN(proj_out,binder.bind("proj_out.weight",0,c.hidden));
  w.proj_out=proj_out;
  c.output_channels=proj_out.rows;

  ZERO_ASSIGN(text_out,binder.bind("txt_in.out_layer.weight",c.hidden,c.hidden));
  ZERO_ASSIGN(text_norm,binder.bind("txt_in.text_norm.weight",1,c.context));
  ZERO_ASSIGN(time_in,binder.bind("time_text_embed.timestep_embedder.linear_1.weight",c.hidden,0));
  ZERO_ASSIGN(time_out,binder.bind("time_text_embed.timestep_embedder.linear_2.weight",c.hidden,c.hidden));
  ZERO_ASSIGN(modulation,binder.bind("modulation.1.weight",4ull*c.hidden,c.hidden));
  ZERO_ASSIGN(norm_out,binder.bind("norm_out.linear.weight",c.hidden,c.hidden));
  w.text_out=text_out; w.text_norm=text_norm; w.time_in=time_in; w.time_out=time_out;
  w.modulation=modulation; w.norm_out=norm_out;

  while (binder.has("transformer_blocks."+std::to_string(c.layers)+".attn.to_q.weight")) ++c.layers;
  if (!c.layers) return failure("Qwen-Image DiT: no transformer blocks",ErrorCode::validation);
  w.blocks.resize(c.layers);
  for (uint32_t i=0;i<c.layers;++i) {
    const std::string name="transformer_blocks."+std::to_string(i)+".";
    DitBlock& block=w.blocks[i];
    ZERO_ASSIGN(q,binder.bind(name+"attn.to_q.weight",c.hidden,c.hidden));
    ZERO_ASSIGN(k,binder.bind(name+"attn.to_k.weight",c.hidden,c.hidden));
    ZERO_ASSIGN(v,binder.bind(name+"attn.to_v.weight",c.hidden,c.hidden));
    ZERO_ASSIGN(o,binder.bind(name+"attn.to_out.0.weight",c.hidden,c.hidden));
    ZERO_ASSIGN(up,binder.bind(name+"img_mlp.gate_up.weight",2ull*c.ffn,c.hidden));
    ZERO_ASSIGN(out,binder.bind(name+"img_mlp.out.weight",c.hidden,c.ffn));
    ZERO_ASSIGN(nq,binder.bind(name+"attn.norm_q.weight",1,c.head_dim));
    ZERO_ASSIGN(nk,binder.bind(name+"attn.norm_k.weight",1,c.head_dim));
    block={q,k,v,o,up,out,nq,nk};
  }
  // The first norm_q and gate_up were bound twice. Anything else unbound means a different model.
  if (binder.bound()-2!=tensors.size())
    return failure("Qwen-Image DiT: unexpected tensors in the file",ErrorCode::validation);
  return w;
}
}

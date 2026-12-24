// The dispatches of the two passes.
#include "qwen-image/dit_gpu_state.hpp"
#include <tuple>

namespace zero::qwen_image {
Status DitGpu::State::row_op(Rows mode, const ZeBuffer& from, const ZeBuffer& p, ZeBuffer& to, uint32_t m, uint32_t w,
                             uint32_t offset) {
  return dispatch("dit_rows",rows,{m,1,1},
      {from,p,to,ZeArg::u32(m),ZeArg::u32(w),ZeArg::u32(static_cast<uint32_t>(mode)),ZeArg::u32(offset)});
}

Status DitGpu::State::small(const Dense& w, const ZeBuffer& from, ZeBuffer& to, uint32_t m) {
  return dispatch("dit_dense",dense,{(m+3)/4,w.rows/8,1},
      {from,*w.words,to,ZeArg::u32(m),ZeArg::u32(w.columns),ZeArg::u32(w.rows)});
}

Status DitGpu::State::add_and_norm(ZeBuffer& stream, const ZeBuffer& from, uint32_t m, uint32_t gate, uint32_t factor) {
  const uint32_t hidden=config.hidden;
  return dispatch("dit_norm_pack",norm_pack,{m,1,1},{stream,from,*factors,*words,ZeArg::u32(m),ZeArg::u32(hidden),
      ZeArg::u32(gate*hidden),ZeArg::u32(factor*hidden)});
}

Status DitGpu::State::project(const Tiled& w, const ZeBuffer& from, ZeBuffer& to, uint32_t m) {
  return dispatch(w.five?"dit_proj_q5k":"dit_proj_q4k",w.five?proj_q5k:proj_q4k,grid(m,w.rows,1024),
      {from,*w.words,to,ZeArg::u32(m),ZeArg::u32(w.columns),ZeArg::u32(w.rows)},512);
}

Status DitGpu::State::time_rows(uint32_t at) {
  ZERO_CHECK(row_op(Rows::time,control,control,*sinusoid,1,time_in.columns,at));
  ZERO_CHECK(small(time_in,*sinusoid,*time_hidden,1));
  ZERO_CHECK(row_op(Rows::silu,*time_hidden,*time_hidden,*time_hidden,1,time_in.rows));
  ZERO_CHECK(small(time_out,*time_hidden,*embedded,1));
  ZERO_CHECK(row_op(Rows::silu,*embedded,*embedded,*embedded,1,config.hidden));
  ZERO_CHECK(small(modulation,*embedded,*mod,1));
  // y - y, then 1 + p for all four rows, then tanh(p) * 1 for the gates and + 0 elsewhere.
  const uint32_t hidden=config.hidden;
  ZERO_CHECK(row_op(Rows::euler,*factors,*minus_one,*factors,8,hidden));
  ZERO_CHECK(row_op(Rows::add,*ones,*mod,*factors,4,hidden));
  ZERO_CHECK(row_op(Rows::add,*mod,*mod,*factors,4,hidden));
  ZERO_CHECK(row_op(Rows::gated_add,*first_gate,*mod,*factors,8,hidden,hidden));
  return row_op(Rows::gated_add,*second_gate,*mod,*factors,8,hidden,3*hidden);
}

Status DitGpu::State::run_blocks(ZeBuffer& stream, uint32_t m, bool prefix) {
  const uint32_t hidden=config.hidden, heads=config.heads, ffn=config.ffn;
  // Rows of `factors`: 1 + p at 0..3, tanh at 4..7; the scales are modulation rows 0 and 2, the gates 1 and 3.
  constexpr uint32_t scale_attention=0, scale_mlp=2, no_gate=4, gate_attention=5, gate_mlp=7;
  for (size_t i=0;i<blocks.size();++i) {
    const Block& b=blocks[i];
    recording->set_section("block "+std::to_string(i));
    // The MLP of the block before is added here; the first block adds nothing.
    ZERO_CHECK(add_and_norm(stream,i?*normed:stream,m,i?gate_mlp:no_gate,scale_attention));
    ZERO_CHECK(dispatch(b.qkv.five?"dit_heads_q5k":"dit_heads_q4k",b.qkv.five?heads_q5k:heads_q4k,grid(m,b.qkv.rows,1024),
        {*words,*b.qkv.words,*queries,prefix?*b.prefix:*image_keys,prefix?*text_rope:*image_rope,*b.norms,ZeArg::u32(m),
         ZeArg::u32(hidden),ZeArg::u32(b.qkv.rows),ZeArg::u32(0)},512));
    // Only the keys and values of the text are read again.
    if (prefix && i+1==blocks.size()) break;
    ZERO_CHECK(dispatch("dit_attn_pack",attention,{((m+7)/8+63)/64,heads,1},
        {*queries,*b.prefix,*image_keys,*words,ZeArg::u32(m),ZeArg::u32(text),ZeArg::u32(prefix?0:image),
         ZeArg::u32(heads),ZeArg::u32(prefix)},512));
    ZERO_CHECK(project(b.out,*words,*normed,m));
    ZERO_CHECK(add_and_norm(stream,*normed,m,gate_attention,scale_mlp));
    ZERO_CHECK(dispatch("dit_swiglu",swiglu,grid(m,ffn,512),
        {*words,*b.up.words,*mlp_words,ZeArg::u32(m),ZeArg::u32(hidden),ZeArg::u32(b.up.rows)},512));
    ZERO_CHECK(project(b.down,*mlp_words,*normed,m));
  }
  recording->set_section({});
  return prefix?Status{}:row_op(Rows::gated_add,*normed,*mod,stream,m,hidden,3*hidden);
}

Status DitGpu::State::record_prefix() {
  ZERO_CHECK(row_op(Rows::rms_norm,context_in,*text_norm,*wide,text,config.context));
  ZERO_CHECK(small(text_in,*wide,*normed,text));
  ZERO_CHECK(row_op(Rows::gelu,*normed,*normed,*normed,text,config.hidden));
  ZERO_CHECK(small(text_out,*normed,*text_hidden,text));
  ZERO_CHECK(time_rows(2));
  for (const auto& [table,m,of_image]:{std::tuple{text_rope,text,0u},{image_rope,image,1u}})
    ZERO_CHECK(dispatch("dit_rope",rope,{m,1,1},
        {*table,ZeArg::u32(of_image),ZeArg::u32(text),ZeArg::u32(height),ZeArg::u32(width)}));
  return run_blocks(*text_hidden,text,true);
}

Status DitGpu::State::record_step() {
  const uint32_t hidden=config.hidden, channels=config.latent_channels;
  ZERO_CHECK(small(img_in,*x,*h,image));
  ZERO_CHECK(time_rows(0));
  ZERO_CHECK(small(norm_out,*embedded,*scale,1));
  ZERO_CHECK(run_blocks(*h,image,false));
  ZERO_CHECK(row_op(Rows::layer_norm,*h,*scale,*normed,image,hidden));
  ZERO_CHECK(small(proj_out,*normed,*velocity,image));
  ZERO_CHECK(row_op(Rows::to_planar,*velocity,*velocity,velocity_out,image,channels));
  return row_op(Rows::euler,*velocity,control,*x,image,channels,1);
}
}

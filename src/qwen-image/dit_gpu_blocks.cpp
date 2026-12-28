// The dispatches of the two passes.
#include "qwen-image/dit_gpu_state.hpp"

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
  const Kernel kernel=of_type(proj_q4k,w.type);
  return dispatch(names[kernel],kernel,grid(m,w.rows,1024),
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

Status DitGpu::State::run_blocks(ZeBuffer& stream, uint32_t m, Condition& c, bool prefix) {
  const uint32_t hidden=config.hidden, heads=config.heads, ffn=config.ffn;
  // Rows of `factors`: 1 + p at 0..3, tanh at 4..7; the scales are modulation rows 0 and 2, the gates 1 and 3.
  constexpr uint32_t scale_attention=0, scale_mlp=2, no_gate=4, gate_attention=5, gate_mlp=7;
  for (size_t i=0;i<blocks.size();++i) {
    const Block& b=blocks[i];
    recording->set_section("block "+std::to_string(i));
    // The MLP of the block before is added here; the first block adds nothing.
    ZERO_CHECK(add_and_norm(stream,i?*normed:stream,m,i?gate_mlp:no_gate,scale_attention));
    const Kernel project_heads=of_type(heads_q4k,b.qkv.type), gated=b.up.type==GgufType::Q8_0?swiglu_q8:swiglu;
    ZERO_CHECK(dispatch(names[project_heads],project_heads,grid(m,b.qkv.rows,1024),
        {*words,*b.qkv.words,*queries,prefix?*c.keys[i]:*image_keys,prefix?*c.text_rope:*c.image_rope,*b.norms,ZeArg::u32(m),
         ZeArg::u32(hidden),ZeArg::u32(b.qkv.rows),ZeArg::u32(0)},512));
    // Only the keys and values of the text are read again.
    if (prefix && i+1==blocks.size()) break;
    ZERO_CHECK(dispatch("dit_attn_pack",attention,{((m+7)/8+63)/64,heads,1},
        {*queries,*c.keys[i],prefix?c.visible:*image_keys,*words,ZeArg::u32(m),ZeArg::u32(c.text),ZeArg::u32(prefix?0:image),
         ZeArg::u32(heads),ZeArg::u32(prefix)},512));
    ZERO_CHECK(project(b.out,*words,*normed,m));
    ZERO_CHECK(add_and_norm(stream,*normed,m,gate_attention,scale_mlp));
    ZERO_CHECK(dispatch(names[gated],gated,grid(m,ffn,512),
        {*words,*b.up.words,*mlp_words,ZeArg::u32(m),ZeArg::u32(hidden),ZeArg::u32(b.up.rows)},512));
    ZERO_CHECK(project(b.down,*mlp_words,*normed,m));
  }
  recording->set_section({});
  // The last block's MLP stays in `normed`: the caller adds it in the kernel that normalizes the sum.
  return {};
}

Status DitGpu::State::embed_prefix(Condition& c) {
  const size_t hidden=size_t(config.hidden)*4, channels=size_t(config.latent_channels)*4;
  ZERO_CHECK(row_op(Rows::rms_norm,c.context_in,*text_norm,*wide,c.rows_in,config.context));
  ZERO_CHECK(small(text_in,*wide,*normed,c.rows_in));
  ZERO_CHECK(row_op(Rows::gelu,*normed,*normed,*normed,c.rows_in,config.hidden));
  // Runs of text and whole pictures, each projected straight to its place in the prefix.
  uint32_t token=0, row=0;
  size_t patch=0;
  const auto text_until=[&](uint32_t end) -> Status {
    if (row==end) return {};
    ZERO_ASSIGN(from,ZeBuffer::view(*normed,row*hidden,(end-row)*hidden));
    ZERO_ASSIGN(to,ZeBuffer::view(*text_hidden,token*hidden,(end-row)*hidden));
    ZERO_CHECK(small(text_out,from,to,end-row));
    token+=end-row;
    row=end;
    return {};
  };
  for (const DitImage& picture:c.references) {
    ZERO_CHECK(text_until(picture.start));
    const uint32_t count=picture.height*picture.width;
    ZERO_ASSIGN(planar,ZeBuffer::view(references_in,patch*channels,count*channels));
    ZERO_ASSIGN(as_rows,ZeBuffer::view(*patches,patch*channels,count*channels));
    ZERO_ASSIGN(to,ZeBuffer::view(*text_hidden,token*hidden,count*hidden));
    ZERO_CHECK(row_op(Rows::to_rows,planar,planar,as_rows,count,config.latent_channels));
    ZERO_CHECK(small(img_in,as_rows,to,count));
    patch+=count;
    token+=count;
    row+=count/4;
  }
  return text_until(c.rows_in);
}

Status DitGpu::State::record_prefix(Condition& c) {
  ZERO_CHECK(embed_prefix(c));
  ZERO_CHECK(time_rows(2));
  ZERO_CHECK(dispatch("dit_rope",rope,{c.text,1,1},{*c.text_rope,c.prefix_positions}));
  ZERO_CHECK(dispatch("dit_rope",rope,{image,1,1},{*c.image_rope,c.image_positions}));
  return run_blocks(*text_hidden,c.text,c,true);
}

Status DitGpu::State::record_step() {
  const uint32_t hidden=config.hidden, channels=config.latent_channels;
  ZERO_CHECK(time_rows(0));
  ZERO_CHECK(small(norm_out,*embedded,*final_scale,1));
  // The image goes through the blocks once for a prompt, against that prompt's keys and values.
  const auto pass=[&](Condition& c, ZeBuffer& to)->Status {
    ZERO_CHECK(small(img_in,*x,*h,image));
    ZERO_CHECK(run_blocks(*h,image,c,false));
    // normed = LayerNorm(h + gate * normed) * (1 + scale), with the last MLP's gate in row 7 of `factors`. h itself
    // stays without that MLP, as nothing reads it again.
    ZERO_CHECK(dispatch("dit_norm_out",norm_out_add,{image,1,1},{*h,*normed,*factors,*final_scale,
        ZeArg::u32(image),ZeArg::u32(hidden),ZeArg::u32(7*hidden),ZeArg::u32(0)}));
    return small(proj_out,*normed,to,image);
  };
  if (conditions.size()==1) {
    ZERO_CHECK(pass(conditions[0],*velocity));
  } else {
    ZERO_CHECK(pass(conditions[0],*guided));
    ZERO_CHECK(pass(conditions[1],*velocity));
    // velocity = N + scale (P - N): guided -= velocity, then velocity += scale * guided.
    ZERO_CHECK(row_op(Rows::euler,*velocity,control,*guided,image,channels,3));
    ZERO_CHECK(row_op(Rows::euler,*guided,control,*velocity,image,channels,4));
  }
  ZERO_CHECK(row_op(Rows::to_planar,*velocity,*velocity,velocity_out,image,channels));
  return row_op(Rows::euler,*velocity,control,*x,image,channels,1);
}
}

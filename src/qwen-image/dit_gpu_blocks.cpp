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

Status DitGpu::State::quantize(const ZeBuffer& from, uint32_t m, uint32_t k, uint32_t stride, bool swiglu) {
  return dispatch("dit_pack",pack,{(m+15)/16*16,k/32,1},
      {from,*words,ZeArg::u32(m),ZeArg::u32(k),ZeArg::u32(stride),ZeArg::u32(swiglu)});
}

Status DitGpu::State::project(const Tiled& w, ZeBuffer& to, uint32_t m) {
  return dispatch("dit_gemm",gemm,{(m+63)/64,w.rows/16,1},
      {*words,*w.words,to,ZeArg::u32(m),ZeArg::u32(w.columns),ZeArg::u32(w.rows),ZeArg::u32(w.five)});
}

Status DitGpu::State::time_rows(uint32_t at) {
  ZERO_CHECK(row_op(Rows::time,control,control,*sinusoid,1,time_in.columns,at));
  ZERO_CHECK(small(time_in,*sinusoid,*time_hidden,1));
  ZERO_CHECK(row_op(Rows::silu,*time_hidden,*time_hidden,*time_hidden,1,time_in.rows));
  ZERO_CHECK(small(time_out,*time_hidden,*embedded,1));
  ZERO_CHECK(row_op(Rows::silu,*embedded,*embedded,*embedded,1,config.hidden));
  return small(modulation,*embedded,*mod,1);
}

Status DitGpu::State::block(const Block& b, ZeBuffer& stream, uint32_t m, bool prefix) {
  const uint32_t hidden=config.hidden, heads=config.heads, ffn=config.ffn;
  const uint32_t prefix_tiles=(text+15)/16*2, image_tiles=(image+15)/16*2, query_tiles=(m+7)/8;
  ZERO_CHECK(row_op(Rows::layer_norm,stream,*mod,*normed,m,hidden,0));
  ZERO_CHECK(quantize(*normed,m,hidden,hidden,false));
  // q into `wide`, which holds two rows of the MLP's width and so at least q.
  ZERO_CHECK(project(b.q,*wide,m));
  ZERO_CHECK(project(b.k,*keys,m));
  ZERO_CHECK(project(b.v,*values,m));
  ZeBuffer& k=prefix?*b.prefix_k:*image_k;
  ZeBuffer& v=prefix?*b.prefix_v:*image_v;
  ZERO_CHECK(dispatch("dit_qkv",qkv,{m,heads,1},
      {*wide,*keys,*values,*b.norm_q,*b.norm_k,*operand_q,k,v,ZeArg::u32(hidden),ZeArg::u32(query_tiles),
       ZeArg::u32(prefix?prefix_tiles:image_tiles),ZeArg::u32(!prefix),ZeArg::u32(text),ZeArg::u32(height),
       ZeArg::u32(width)}));
  ZERO_CHECK(dispatch("dit_attn",attention,{query_tiles,heads,1},
      {*operand_q,*b.prefix_k,*b.prefix_v,*image_k,*image_v,*mixed,ZeArg::u32(hidden),ZeArg::u32(m),
       ZeArg::u32(query_tiles),ZeArg::u32(text),ZeArg::u32(prefix_tiles),ZeArg::u32(prefix?0:image),
       ZeArg::u32(image_tiles),ZeArg::u32(prefix),ZeArg::u32(1)}));
  ZERO_CHECK(quantize(*mixed,m,hidden,hidden,false));
  ZERO_CHECK(project(b.out,*normed,m));
  ZERO_CHECK(row_op(Rows::gated_add,*normed,*mod,stream,m,hidden,hidden));
  ZERO_CHECK(row_op(Rows::layer_norm,stream,*mod,*normed,m,hidden,2*hidden));
  ZERO_CHECK(quantize(*normed,m,hidden,hidden,false));
  ZERO_CHECK(project(b.up,*wide,m));
  ZERO_CHECK(quantize(*wide,m,ffn,2*ffn,true));
  ZERO_CHECK(project(b.down,*normed,m));
  return row_op(Rows::gated_add,*normed,*mod,stream,m,hidden,3*hidden);
}

Status DitGpu::State::record_prefix() {
  ZERO_CHECK(row_op(Rows::rms_norm,context_in,*text_norm,*wide,text,config.context));
  ZERO_CHECK(small(text_in,*wide,*normed,text));
  ZERO_CHECK(row_op(Rows::gelu,*normed,*normed,*normed,text,config.hidden));
  ZERO_CHECK(small(text_out,*normed,*text_hidden,text));
  ZERO_CHECK(time_rows(2));
  for (size_t i=0;i<blocks.size();++i) {
    recording->set_section("block "+std::to_string(i));
    ZERO_CHECK(block(blocks[i],*text_hidden,text,true));
  }
  recording->set_section({});
  return {};
}

Status DitGpu::State::record_step() {
  const uint32_t hidden=config.hidden, channels=config.latent_channels;
  ZERO_CHECK(small(img_in,*x,*h,image));
  ZERO_CHECK(time_rows(0));
  ZERO_CHECK(small(norm_out,*embedded,*scale,1));
  for (size_t i=0;i<blocks.size();++i) {
    recording->set_section("block "+std::to_string(i));
    ZERO_CHECK(block(blocks[i],*h,image,false));
  }
  recording->set_section({});
  ZERO_CHECK(row_op(Rows::layer_norm,*h,*scale,*normed,image,hidden));
  ZERO_CHECK(small(proj_out,*normed,*velocity,image));
  ZERO_CHECK(row_op(Rows::to_planar,*velocity,*velocity,velocity_out,image,channels));
  return row_op(Rows::euler,*velocity,control,*x,image,channels,1);
}
}

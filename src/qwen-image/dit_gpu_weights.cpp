// Weights and activation buffers on the device.
#include "format/qwen4_decode.hpp"
#include "qwen-image/dit_gpu_state.hpp"
#include "qwen-image/dit_tiles.hpp"
#include <bit>

namespace zero::qwen_image {
namespace {
[[nodiscard]] Result<std::vector<float>> decode(const Matrix& w) {
  ZERO_ASSIGN(row_bytes,qwen4_row_bytes(w.type,w.columns));
  if (!w.rows || w.raw.size()!=row_bytes*w.rows) return failure("Qwen-Image: weight size mismatch",ErrorCode::validation);
  std::vector<float> out(size_t(w.rows)*w.columns);
  for (size_t r=0;r<w.rows;++r)
    ZERO_CHECK(qwen4_decode_row(w.type,w.raw.subspan(r*row_bytes,row_bytes),std::span(out).subspan(r*w.columns,w.columns)));
  return out;
}
}

Result<ZeBuffer*> DitGpu::State::device(size_t bytes) {
  ZERO_ASSIGN(buffer,ZeBuffer::create(*context,bytes,ZeMemory::device));
  device_total+=bytes;
  buffers.push_back(std::move(buffer));
  return &buffers.back();
}

Result<DitGpu::State::Tiled> DitGpu::State::upload(const Matrix& w) {
  ZERO_ASSIGN(tiled,tile_weight(w));
  ZERO_ASSIGN(buffer,device(tiled.words.size()*4));
  ZERO_CHECK(context->copy(buffer->mapped(),tiled.words.data(),buffer->size()));
  return Tiled{buffer,tiled.rows,tiled.columns,tiled.five};
}

Result<DitGpu::State::Dense> DitGpu::State::upload_dense(const Matrix& w) {
  if (w.rows%8) return failure("Qwen-Image DiT: a projection's rows are not a multiple of 8",ErrorCode::unsupported);
  ZERO_ASSIGN(decoded,decode(w));
  std::vector<float> tiled(decoded.size());
  for (size_t r=0;r<w.rows;++r)
    for (size_t c=0;c<w.columns;++c) tiled[(r/8*w.columns+c)*8+r%8]=decoded[r*w.columns+c];
  ZERO_ASSIGN(buffer,device(tiled.size()*4));
  ZERO_CHECK(context->copy(buffer->mapped(),tiled.data(),buffer->size()));
  return Dense{buffer,w.rows,w.columns};
}

Result<ZeBuffer*> DitGpu::State::upload_vector(const Matrix& w) {
  ZERO_ASSIGN(decoded,decode(w));
  ZERO_ASSIGN(buffer,device(decoded.size()*4));
  ZERO_CHECK(context->copy(buffer->mapped(),decoded.data(),buffer->size()));
  return buffer;
}

Status DitGpu::State::upload_weights(const DitWeights& w) {
  const std::pair<Dense*,const Matrix*> small_ones[]={{&img_in,&w.img_in},{&time_in,&w.time_in},
      {&time_out,&w.time_out},{&modulation,&w.modulation},{&norm_out,&w.norm_out},{&proj_out,&w.proj_out},
      {&text_in,&w.text_in},{&text_out,&w.text_out}};
  for (const auto& [to,from]:small_ones) {
    ZERO_ASSIGN(uploaded,upload_dense(*from));
    *to=uploaded;
  }
  ZERO_ASSIGN(norm,upload_vector(w.text_norm));
  text_norm=norm;
  const uint32_t key_tiles=(text+15)/16*2;
  for (const DitBlock& from:w.blocks) {
    Block b;
    const std::pair<Tiled*,const Matrix*> projections[]={{&b.q,&from.to_q},{&b.k,&from.to_k},{&b.v,&from.to_v},
        {&b.out,&from.to_out},{&b.up,&from.gate_up},{&b.down,&from.out}};
    for (const auto& [to,matrix]:projections) {
      ZERO_ASSIGN(uploaded,upload(*matrix));
      *to=uploaded;
    }
    ZERO_ASSIGN(nq,upload_vector(from.norm_q));
    ZERO_ASSIGN(nk,upload_vector(from.norm_k));
    ZERO_ASSIGN(pk,device(size_t(config.heads)*key_tiles*2048));
    ZERO_ASSIGN(pv,device(size_t(config.heads)*(key_tiles/2)*4096));
    b.norm_q=nq; b.norm_k=nk; b.prefix_k=pk; b.prefix_v=pv;
    blocks.push_back(b);
  }
  return {};
}

Status DitGpu::State::allocate() {
  const uint32_t hidden=config.hidden, most=std::max(text,image), widest=std::max(hidden,config.ffn);
  const size_t m16=(size_t(most)+15)/16*16, row=size_t(most)*hidden*4;
  const uint32_t key_tiles=(image+15)/16*2, query_tiles=(most+7)/8;
  const std::pair<ZeBuffer**,size_t> sizes[]={
      {&x,size_t(image)*config.latent_channels*4},{&h,size_t(image)*hidden*4},{&text_hidden,size_t(text)*hidden*4},
      {&normed,row},{&words,m16*(widest/32)*(8+64)*4},{&wide,size_t(most)*std::max({2*config.ffn,hidden,config.context})*4},{&keys,row},{&values,row},
      {&mixed,row},{&operand_q,size_t(config.heads)*query_tiles*2048},
      {&image_k,size_t(config.heads)*key_tiles*2048},{&image_v,size_t(config.heads)*(key_tiles/2)*4096},
      {&sinusoid,size_t(time_in.columns)*4},{&time_hidden,size_t(time_in.rows)*4},{&embedded,size_t(hidden)*4},
      {&mod,size_t(hidden)*4*4},{&scale,size_t(hidden)*4},
      {&velocity,size_t(image)*config.latent_channels*4}};
  for (const auto& [to,bytes]:sizes) {
    ZERO_ASSIGN(buffer,device(bytes));
    *to=buffer;
  }
  return {};
}
}

// Weights and activation buffers on the device.
#include "format/qwen4_decode.hpp"
#include "qwen-image/dit_gpu_state.hpp"
#include <algorithm>
#include <array>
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

Result<ZeBuffer*> DitGpu::State::device(size_t bytes, ZeMemory memory) {
  // Zero-filling is work for the compute queue unless it goes to the copy engine.
  const bool fill=beside && memory==ZeMemory::device;
  ZERO_ASSIGN(buffer,ZeBuffer::create(*context,bytes,fill?ZeMemory::device_unfilled:memory));
  if (fill) ZERO_CHECK(context->fill_zero_beside(buffer.mapped(),bytes));
  device_total+=bytes;
  buffers.push_back(std::move(buffer));
  return &buffers.back();
}

Status DitGpu::State::copy(void* destination, const void* source, size_t bytes) {
  return beside?context->copy_beside(destination,source,bytes):context->copy(destination,source,bytes);
}

Result<DitGpu::State::Tiled> DitGpu::State::upload(Result<TiledShape> made, const ZeBuffer& staged) {
  if (!made) return std::unexpected(made.error());
  ZERO_ASSIGN(buffer,device(made->word_count*4,ZeMemory::device_unfilled));  // the copy writes all of it
  ZERO_CHECK(copy(buffer->mapped(),staged.mapped(),buffer->size()));
  return Tiled{buffer,made->rows,made->columns,made->type};
}

Result<DitGpu::State::Dense> DitGpu::State::upload_dense(const Matrix& w) {
  if (w.rows%8) return failure("Qwen-Image DiT: a projection's rows are not a multiple of 8",ErrorCode::unsupported);
  ZERO_ASSIGN(decoded,decode(w));
  std::vector<float> tiled(decoded.size());
  for (size_t r=0;r<w.rows;++r)
    for (size_t c=0;c<w.columns;++c) tiled[(r/8*w.columns+c)*8+r%8]=decoded[r*w.columns+c];
  ZERO_ASSIGN(buffer,device(tiled.size()*4));
  ZERO_CHECK(copy(buffer->mapped(),tiled.data(),buffer->size()));
  return Dense{buffer,w.rows,w.columns};
}

Result<ZeBuffer*> DitGpu::State::upload_vector(const Matrix& w) {
  ZERO_ASSIGN(decoded,decode(w));
  ZERO_ASSIGN(buffer,device(decoded.size()*4));
  ZERO_CHECK(copy(buffer->mapped(),decoded.data(),buffer->size()));
  return buffer;
}

Status DitGpu::State::upload_weights(const DitWeights& w) {
  const std::pair<Dense*,const Matrix*> small_ones[]={{&img_in,&w.img_in},{&time_in,&w.time_in},
      {&time_out,&w.time_out},{&modulation,&w.modulation},{&norm_out,&w.norm_out},{&proj_out,&w.proj_out},
      {&text_in,&w.text_in},{&text_out,&w.text_out}};
  for (const auto& [to,from]:small_ones) {
    ZERO_ASSIGN(read,read_matrix(w.file,*from));
    ZERO_ASSIGN(uploaded,upload_dense(read));
    *to=uploaded;
  }
  ZERO_ASSIGN(read,read_matrix(w.file,w.text_norm));
  ZERO_ASSIGN(norm,upload_vector(read));
  text_norm=norm;
  std::vector<float> row(size_t(config.hidden)*8,0.0f);
  const float minus=-1.0f;
  const auto constant=[&](ZeBuffer*& to, const void* from, size_t bytes)->Status {
    ZERO_ASSIGN(buffer,device(bytes));
    to=buffer;
    return copy(buffer->mapped(),from,bytes);
  };
  for (const auto& [to,at]:{std::pair{&first_gate,5u},{&second_gate,7u}}) {
    std::ranges::fill(row,0.0f);
    std::fill_n(row.begin()+size_t(at)*config.hidden,config.hidden,1.0f);
    ZERO_CHECK(constant(*to,row.data(),row.size()*4));
  }
  std::ranges::fill(row,1.0f);
  ZERO_CHECK(constant(ones,row.data(),row.size()*4));
  ZERO_CHECK(constant(minus_one,&minus,4));
  // Each weight is tiled into host memory, which the GPU copies from 4.5 times faster than from ordinary memory.
  size_t largest=1;
  for (const DitBlock& from:w.blocks)
    largest=std::max({largest,tiled_words(from.to_q,3),tiled_words(from.to_out),tiled_words(from.gate_up),tiled_words(from.out)});
  ZERO_ASSIGN(staged,ZeBuffer::create(*context,largest*4,ZeMemory::host));
  const std::span<uint32_t> tiles{staged.data<uint32_t>(),largest};
  // A block's weights are read from the file while the block before it is tiled and copied.
  const auto ahead=[&](size_t block)->Status {
    if (!w.file || block>=w.blocks.size()) return {};
    const DitBlock& b=w.blocks[block];
    const std::array tensors{b.to_q.raw,b.to_k.raw,b.to_v.raw,b.to_out.raw,b.gate_up.raw,b.out.raw,b.norm_q.raw,
        b.norm_k.raw};
    return w.file->ahead(tensors);
  };
  ZERO_CHECK(ahead(0));
  for (size_t block=0;block<w.blocks.size();++block) {
    DitBlock from=w.blocks[block];
    for (Matrix* m:{&from.to_q,&from.to_k,&from.to_v,&from.to_out,&from.gate_up,&from.out,&from.norm_q,&from.norm_k}) {
      ZERO_ASSIGN(bytes,read_matrix(w.file,*m));
      *m=bytes;
    }
    ZERO_CHECK(ahead(block+1));
    Block b;
    if (from.gate_up.type!=GgufType::Q4_K && from.gate_up.type!=GgufType::Q8_0)
      return failure("Qwen-Image DiT: gate and up have to be Q4_K or Q8_0",ErrorCode::unsupported);
    const Matrix *const heads[]={&from.to_q,&from.to_k,&from.to_v}, *const out[]={&from.to_out}, *const down[]={&from.out};
    ZERO_ASSIGN(qkv,upload(tile_weight(heads,tiles),staged));
    ZERO_ASSIGN(mixed,upload(tile_weight(out,tiles),staged));
    ZERO_ASSIGN(up,upload(tile_gate_up(from.gate_up,tiles),staged));
    ZERO_ASSIGN(narrow,upload(tile_weight(down,tiles),staged));
    ZERO_ASSIGN(norms,decode(from.norm_q));
    ZERO_ASSIGN(key_norm,decode(from.norm_k));
    norms.insert(norms.end(),key_norm.begin(),key_norm.end());
    b.qkv=qkv; b.out=mixed; b.up=up; b.down=narrow;
    ZERO_CHECK(constant(b.norms,norms.data(),norms.size()*4));
    blocks.push_back(b);
  }
  return {};
}

Status DitGpu::State::allocate() {
  uint32_t text=0;  // the longest prefix
  for (const Condition& c:conditions) text=std::max(text,c.text);
  const uint32_t hidden=config.hidden, most=std::max(text,image);
  const size_t m16=(size_t(most)+15)/16*16, row=size_t(most)*hidden*4;
  // Buffers start as zeros, which the positions of missing tokens in the last 16 rely on.
  const size_t image_groups=(image+15)/16, text_groups=(text+15)/16, groups=std::max(image_groups,text_groups);
  // words: 1,152 bytes per 16 tokens and 32 channels. Queries, and keys with values: 4,096 and 8,192 per head and 16 tokens.
  const std::pair<ZeBuffer**,size_t> sizes[]={
      {&x,size_t(image)*config.latent_channels*4},{&h,size_t(image)*hidden*4},{&text_hidden,size_t(text)*hidden*4},
      {&normed,row},{&words,m16*(hidden/32)*72},{&mlp_words,m16*(config.ffn/32)*72},
      {&wide,size_t(text)*config.context*4},{&queries,size_t(config.heads)*groups*4096},
      {&image_keys,size_t(config.heads)*image_groups*8192},{&factors,size_t(hidden)*8*4},
      {&sinusoid,size_t(time_in.columns)*4},{&time_hidden,size_t(time_in.rows)*4},{&embedded,size_t(hidden)*4},
      {&mod,size_t(hidden)*4*4},{&final_scale,size_t(hidden)*4},
      {&velocity,size_t(image)*config.latent_channels*4}};
  for (const auto& [to,bytes]:sizes) {
    ZERO_ASSIGN(buffer,device(bytes));
    *to=buffer;
  }
  if (conditions.size()>1) {
    ZERO_ASSIGN(buffer,device(size_t(image)*config.latent_channels*4));
    guided=buffer;
  }
  for (Condition& c:conditions) {
    ZERO_ASSIGN(text_table,device((size_t(c.text)+15)/16*16384));
    ZERO_ASSIGN(image_table,device(image_groups*16384));
    c.text_rope=text_table;
    c.image_rope=image_table;
    for (size_t block=0;block<blocks.size();++block) {
      ZERO_ASSIGN(keys,device(size_t(config.heads)*((c.text+15)/16)*8192));
      c.keys.push_back(keys);
    }
  }
  return {};
}
}

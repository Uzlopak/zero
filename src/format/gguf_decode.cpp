// Block layouts follow ggml. K-quant blocks hold 256 values.
#include "format/gguf_decode.hpp"
#include "format/fp16.hpp"
#include "format/q8_codec.hpp"

#include <bit>
#include <cstring>

namespace zero {
namespace {
float half(const uint8_t* p) {
  uint16_t bits;
  std::memcpy(&bits,p,2);
  return fp16_value(bits);
}
// Q4_K/Q5_K block of 256 weights, byte offsets: FP16 d at 0, FP16 dmin at 2, 12 packed scale bytes at 4, then at 16
// the q bytes (Q4_K: 128) or 32 bytes of fifth bits followed by the q bytes (Q5_K). j is a sub-block of 32 weights and
// l a weight within it. Each sub-block has a 6-bit scale and minimum: bytes 0-3 and 4-7 hold the low six bits for
// j 0-3; for j 4-7 the low four bits are the nibbles of bytes 8-11 and the top two are bits 6-7 of the first eight.
// Sub-blocks j and j^1 share 32 q bytes: even j takes the low nibble, odd j the high one. value = d*scale*q - dmin*min.
void scale_min(unsigned j, const uint8_t* q, unsigned& scale, unsigned& minimum) {
  if (j<4) { scale=q[j]&63u; minimum=q[j+4]&63u; return; }
  scale=(q[j+4]&0xfu)|((q[j-4]>>6u)<<4u);
  minimum=(q[j+4]>>4u)|((q[j]>>6u)<<4u);
}
// `high` holds Q5_K's fifth bits and is null for Q4_K.
void k45(const uint8_t* block, const uint8_t* high, const uint8_t* low, float* y) {
  const float d=half(block), dmin=half(block+2);
  const uint8_t* scales=block+4;
  for (unsigned j=0;j<8;++j) {
    unsigned scale=0, minimum=0;
    scale_min(j,scales,scale,minimum);
    const float step=d*float(scale), floor=dmin*float(minimum);
    for (unsigned l=0;l<32;++l) {
      const unsigned byte=low[(j/2)*32+l];
      unsigned q=j%2?byte>>4u:byte&0xfu;
      if (high && (high[l]&(1u<<j))) q+=16;
      y[j*32+l]=step*float(q)-floor;
    }
  }
}
void q4k(const uint8_t* block, float* y) { k45(block,nullptr,block+16,y); }
void q5k(const uint8_t* block, float* y) { k45(block,block+16,block+48,y); }
// Q6_K: 4 low bits in ql, 2 high bits in qh, one int8 scale per 16 values.
void k6(const uint8_t* block, float* y) {
  const uint8_t *low=block, *high=block+128, *scales=block+192;
  const float d=half(block+208);
  for (unsigned half_block=0;half_block<2;++half_block)
    for (unsigned part=0;part<4;++part)
      for (unsigned l=0;l<32;++l) {
        const unsigned byte=low[half_block*64+(part%2)*32+l];
        const unsigned nibble=part<2?byte&0xfu:byte>>4u;
        const unsigned top=(high[half_block*32+l]>>(2*part))&3u;
        const auto scale=std::bit_cast<int8_t>(scales[half_block*8+part*2+l/16]);
        y[half_block*128+part*32+l]=d*float(scale)*float(int(nibble|(top<<4u))-32);
      }
}
// IQ4_XS: 8 sub-blocks of 32 with 6-bit scales and a nonlinear 4-bit codebook.
void iq4(const uint8_t* block, float* y) {
  constexpr float codebook[16]{-127,-104,-83,-65,-49,-35,-22,-10,1,13,25,38,53,69,89,113};
  const float d=half(block);
  const unsigned high=unsigned(block[2])|unsigned(block[3])<<8u;
  const uint8_t *low=block+4, *indices=block+8;
  for (unsigned j=0;j<8;++j) {
    const unsigned scale=((low[j/2]>>(4*(j%2)))&0xfu)|(((high>>(2*j))&3u)<<4u);
    const float step=d*float(int(scale)-32);
    for (unsigned l=0;l<16;++l) {
      y[j*32+l]=step*codebook[indices[j*16+l]&0xfu];
      y[j*32+16+l]=step*codebook[indices[j*16+l]>>4u];
    }
  }
}
void q8(const uint8_t* block, float* y) {
  const float d=half(block);
  for (size_t l=0;l<kQ8BlockValues;++l) y[l]=d*float(std::bit_cast<int8_t>(block[kQ8ScaleBytes+l]));
}
// The formats decoded here: NVFP4 rows are not.
bool decodable(GgufType type) {
  switch (type) {
    case GgufType::F32: case GgufType::F16: case GgufType::BF16: case GgufType::Q8_0: case GgufType::Q4_K:
    case GgufType::Q5_K: case GgufType::Q6_K: case GgufType::IQ4_XS: return true;
    case GgufType::NVFP4: case GgufType::Unknown: return false;
  }
  return false;
}
// `decode` over the blocks of a row, each with the values it holds.
template <class Decode>
void each_block(std::span<const uint8_t> raw, std::span<float> out, GgufBlock block, Decode decode) {
  for (size_t i=0;i<out.size()/block.values;++i) decode(raw.data()+i*block.bytes,out.data()+i*block.values);
}
}

Result<size_t> gguf_row_bytes(GgufType type, size_t values) {
  const auto block=gguf_block(type);
  if (!decodable(type) || !block || !values || values%block->values) return failure("unsupported row format or width");
  return values/block->values*block->bytes;
}

Status gguf_decode_row(GgufType type, std::span<const uint8_t> raw, std::span<float> out) {
  ZERO_ASSIGN(bytes,gguf_row_bytes(type,out.size()));
  if (raw.size()!=bytes) return failure("row size mismatch");
  const GgufBlock block=*gguf_block(type);
  switch (type) {
    case GgufType::F32: std::memcpy(out.data(),raw.data(),bytes); break;
    case GgufType::F16: each_block(raw,out,block,[](const uint8_t* in, float* y) { *y=half(in); }); break;
    case GgufType::BF16:
      each_block(raw,out,block,[](const uint8_t* in, float* y) {
        *y=std::bit_cast<float>(uint32_t(in[0])<<16u|uint32_t(in[1])<<24u);
      });
      break;
    case GgufType::Q8_0: each_block(raw,out,block,q8); break;
    case GgufType::Q4_K: each_block(raw,out,block,q4k); break;
    case GgufType::Q5_K: each_block(raw,out,block,q5k); break;
    case GgufType::Q6_K: each_block(raw,out,block,k6); break;
    case GgufType::IQ4_XS: each_block(raw,out,block,iq4); break;
    case GgufType::NVFP4: case GgufType::Unknown: break;  // refused above
  }
  return {};
}
}

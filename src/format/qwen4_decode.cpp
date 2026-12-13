// Block layouts follow ggml. K-quant blocks hold 256 values.
#include "format/qwen4_decode.hpp"

#include <bit>
#include <cstring>

namespace zero {
namespace {
float half(const uint8_t* p) {
  _Float16 value;
  std::memcpy(&value,p,2);
  return float(value);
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
void k45(const uint8_t* block, bool five, float* y) {
  const float d=half(block), dmin=half(block+2);
  const uint8_t *scales=block+4, *high=block+16, *low=block+(five?48:16);
  for (unsigned j=0;j<8;++j) {
    unsigned scale=0, minimum=0;
    scale_min(j,scales,scale,minimum);
    const float step=d*float(scale), floor=dmin*float(minimum);
    for (unsigned l=0;l<32;++l) {
      const unsigned byte=low[(j/2)*32+l];
      unsigned q=j%2?byte>>4u:byte&0xfu;
      if (five && (high[l]&(1u<<j))) q+=16;
      y[j*32+l]=step*float(q)-floor;
    }
  }
}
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
struct Layout { size_t values, bytes; };
Layout layout(GgufType type) {
  switch (type) {
    case GgufType::F32: return {1,4};
    case GgufType::F16: case GgufType::BF16: return {1,2};
    case GgufType::Q8_0: return {32,34};
    case GgufType::Q4_K: return {256,144};
    case GgufType::Q5_K: return {256,176};
    case GgufType::Q6_K: return {256,210};
    case GgufType::IQ4_XS: return {256,136};
    default: return {0,0};
  }
}
}

Result<size_t> qwen4_row_bytes(GgufType type, size_t values) {
  const auto block=layout(type);
  if (!block.values || !values || values%block.values) return failure("Qwen4: unsupported row format or width");
  return values/block.values*block.bytes;
}

Status qwen4_decode_row(GgufType type, std::span<const uint8_t> raw, std::span<float> out) {
  ZERO_ASSIGN(bytes,qwen4_row_bytes(type,out.size()));
  if (raw.size()!=bytes) return failure("Qwen4: row size mismatch");
  const auto block=layout(type);
  for (size_t i=0;i<out.size()/block.values;++i) {
    const uint8_t* in=raw.data()+i*block.bytes;
    float* y=out.data()+i*block.values;
    if (type==GgufType::F32) std::memcpy(y,in,4);
    else if (type==GgufType::F16) *y=half(in);
    else if (type==GgufType::BF16) *y=std::bit_cast<float>(uint32_t(in[0])<<16u|uint32_t(in[1])<<24u);
    else if (type==GgufType::Q8_0)
      for (unsigned l=0;l<32;++l) y[l]=half(in)*float(std::bit_cast<int8_t>(in[2+l]));
    else if (type==GgufType::Q4_K) k45(in,false,y);
    else if (type==GgufType::Q5_K) k45(in,true,y);
    else if (type==GgufType::Q6_K) k6(in,y);
    else iq4(in,y);
  }
  return {};
}
}

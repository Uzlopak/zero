// What `dit_pack` then `dit_gemm` compute: y[token][row] = sum over columns of W[row][column] * x[token][column],
// x quantized to INT16 per token and 32 channels, W tiled Q4_K or Q5_K (dit_tiles.hpp). The integer dot of 32
// columns is exact; the float sum over them runs in column order.
#include "studio/image_reference.hpp"
#include <algorithm>
#include <bit>
#include <cmath>

namespace zero {
Result<std::vector<char>> studio_reference_dit_gemm(const StudioCase& spec, const StudioBytes& inputs) {
  if (spec.stages.size()!=2) return failure("studio: dit_gemm runs after dit_pack");
  const ImageReference pack(spec,inputs,0), gemm(spec,inputs,1);
  ZERO_ASSIGN(stride,pack.u32(4));
  ZERO_ASSIGN(swiglu,pack.u32(5));
  ZERO_ASSIGN(m,gemm.u32(3));
  ZERO_ASSIGN(k,gemm.u32(4));
  ZERO_ASSIGN(n,gemm.u32(5));
  ZERO_ASSIGN(five,gemm.u32(6));
  if (!k || k%256 || n%16 || stride<(swiglu?2*k:k)) return failure("studio: dit_gemm shape");
  const size_t dwords=five?44:36, low=five?12:4, blocks=k/256;
  ZERO_ASSIGN(x,pack.input<float>(0,size_t(m)*stride));
  ZERO_ASSIGN(w,gemm.input<uint32_t>(1,size_t(n)*blocks*dwords));
  ZERO_ASSIGN(y,gemm.output<float>(2,size_t(m)*n));
  for (size_t t=0;t<m;++t)
    for (size_t g=0;g<k/32;++g) {
      float v[32], peak=0;
      for (size_t c=0;c<32;++c) {
        const size_t at=t*stride+g*32+c;
        v[c]=swiglu?x[at]/(1.0f+std::exp(-x[at]))*x[at+k]:x[at];
        peak=std::max(peak,std::abs(v[c]));
      }
      const float factor=peak>0?32767.0f/peak:0.0f, scale=peak*(1.0f/32767.0f);
      int q[32], total=0;
      for (size_t c=0;c<32;++c) {
        q[c]=int(std::nearbyint(v[c]*factor));
        total+=q[c];
      }
      const size_t block=g/8, j=g%8;
      for (size_t row=0;row<n;++row) {
        const uint32_t* tile=w.data()+(row/8*blocks+block)*dwords*8;
        const auto word=[&](size_t d) { return tile[d*8+row%8]; };
        int dot=0;
        for (size_t e=0;e<8;++e) {
          const uint32_t nibbles=(word(low+j/2*8+e)>>(4*(j&1)))&0x0F0F0F0Fu;
          const uint32_t fifth=five?((word(4+e)>>j)&0x01010101u)<<4:0u;
          const uint32_t bytes=nibbles|fifth;
          for (size_t b=0;b<4;++b) dot+=q[e*4+b]*int((bytes>>(8*b))&255u);
        }
        const float d=float(std::bit_cast<std::float16_t>(uint16_t(word(0))));
        const float dmin=float(std::bit_cast<std::float16_t>(uint16_t(word(0)>>16)));
        uint32_t high, minimum;
        if (j<4) {
          high=(word(1)>>(8*j))&63u;
          minimum=(word(2)>>(8*j))&63u;
        } else {
          const size_t sh=8*(j-4);
          const uint32_t byte=(word(3)>>sh)&255u;
          high=(byte&15u)|(((word(1)>>sh)>>6&3u)<<4);
          minimum=(byte>>4)|(((word(2)>>sh)>>6&3u)<<4);
        }
        y[t*n+row]+=scale*(float(dot)*(d*float(high))-float(total)*(dmin*float(minimum)));
      }
    }
  return studio_bytes(y);
}
}

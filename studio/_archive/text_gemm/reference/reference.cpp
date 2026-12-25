// What `dit_pack` then `text_gemm` compute: dit_gemm's product for Q8_0 weights (tile_q8: per eight rows and 32
// columns, eight float scales and then dword e * 8 + l = columns 4e..4e+3 of row l).
#include "studio/image_reference.hpp"
#include <algorithm>
#include <bit>
#include <cmath>

namespace zero {
Result<std::vector<char>> studio_reference_text_gemm(const StudioCase& spec, const StudioBytes& inputs) {
  if (spec.stages.size()!=2) return failure("studio: text_gemm runs after dit_pack");
  const ImageReference pack(spec,inputs,0), gemm(spec,inputs,1);
  ZERO_ASSIGN(stride,pack.u32(4));
  ZERO_ASSIGN(m,gemm.u32(3));
  ZERO_ASSIGN(k,gemm.u32(4));
  ZERO_ASSIGN(n,gemm.u32(5));
  if (!k || k%32 || n%16 || stride<k) return failure("studio: text_gemm shape");
  const size_t groups=k/32;
  ZERO_ASSIGN(x,pack.input<float>(0,size_t(m)*stride));
  ZERO_ASSIGN(w,gemm.input<uint32_t>(1,size_t(n)/8*groups*72));
  ZERO_ASSIGN(y,gemm.output<float>(2,size_t(m)*n));
  for (size_t t=0;t<m;++t)
    for (size_t g=0;g<groups;++g) {
      const float* v=x.data()+t*stride+g*32;
      float peak=0;
      for (size_t c=0;c<32;++c) peak=std::max(peak,std::abs(v[c]));
      const float factor=peak>0?32767.0f/peak:0.0f, scale=peak*(1.0f/32767.0f);
      int q[32];
      for (size_t c=0;c<32;++c) q[c]=int(std::nearbyint(v[c]*factor));
      for (size_t row=0;row<n;++row) {
        const uint32_t* tile=w.data()+(row/8*groups+g)*72;
        int dot=0;
        for (size_t c=0;c<32;++c) dot+=q[c]*int(static_cast<int8_t>(tile[8+c/4*8+row%8]>>(8*(c%4))));
        y[t*n+row]+=scale*(float(dot)*std::bit_cast<float>(tile[row%8]));
      }
    }
  return studio_bytes(y);
}
}

#include "native_quant.hpp"
#include <array>
#include <cmath>

namespace zero {
Result<float> native_e4m3(uint8_t code) {
  if ((code&127u)==127u) return failure("native E4M3FN NaN",ErrorCode::validation);
  const unsigned exponent=(code&127u)>>3u, mantissa=code&7u;
  const float value=exponent?std::ldexp(1.0f+float(mantissa)/8.0f,int(exponent)-7):
                              std::ldexp(float(mantissa),-9);
  return code&128u?-value:value;
}
Result<float> native_e8m0(uint8_t code) {
  if (code==255u) return failure("native UE8M0 NaN",ErrorCode::validation);
  return std::ldexp(1.0f,int(code)-127);
}
Status native_nvfp4_row(std::span<const uint8_t> packed,std::span<const uint8_t> scales,
    float amax,float denominator,std::span<float> output) {
  if (output.empty() || output.size()%16 || packed.size()!=output.size()/2 ||
      scales.size()!=output.size()/16 || !std::isfinite(amax) || amax<0 ||
      !std::isfinite(denominator) || denominator<=0)
    return failure("invalid native NVFP4 row",ErrorCode::validation);
  constexpr std::array<float,8> magnitude{0,0.5f,1,1.5f,2,3,4,6};
  const float outer=amax/denominator;
  // Native bytes pair adjacent K positions: low nibble K=2b, high K=2b+1.
  // Scales are separate E4M3 bytes per K16, with FP32 amax/denominator per expert.
  for(size_t group=0;group<scales.size();++group) {
    ZERO_ASSIGN(scale,native_e4m3(scales[group]));
    for(size_t k=0;k<16;++k) {
      const auto code=(packed[group*8+k/2]>>(4*(k&1)))&15u;
      const float fp4=code&8u?-magnitude[code&7u]:magnitude[code&7u];
      const float value=(fp4*scale)*outer;
      if (!std::isfinite(value)) return failure("native NVFP4 overflow",ErrorCode::validation);
      output[group*16+k]=value;
    }
  }
  return {};
}
Status native_mxfp8_row(std::span<const uint8_t> packed,std::span<const uint8_t> scales,
    std::span<float> output) {
  if (output.empty() || output.size()%32 || packed.size()!=output.size() || scales.size()!=output.size()/32)
    return failure("invalid native MXFP8 row",ErrorCode::validation);
  for(size_t group=0;group<scales.size();++group) {
    ZERO_ASSIGN(scale,native_e8m0(scales[group]));
    for(size_t k=0;k<32;++k) {
      ZERO_ASSIGN(fp8,native_e4m3(packed[group*32+k]));
      const float value=fp8*scale;
      if (!std::isfinite(value)) return failure("native MXFP8 overflow",ErrorCode::validation);
      output[group*32+k]=value;
    }
  }
  return {};
}
}

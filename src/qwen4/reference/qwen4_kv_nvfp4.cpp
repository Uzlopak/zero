#include "qwen4/reference/qwen4_kv_nvfp4.hpp"

#include <algorithm>
#include <bit>
#include <cmath>
#include <vector>

namespace zero {
namespace {
// The E4M3 byte nearest a magnitude in [2^-9, 448]: codes 0x01..0x7E increase with their value, so the first
// at or above it and the one before bound it; a midpoint goes to the even code (an even mantissa).
uint8_t e4m3_nearest(float magnitude) {
  uint8_t above=1;
  while (above<0x7E && qwen4_e4m3(above)<magnitude) ++above;
  const uint8_t below=uint8_t(above-1);
  const double low=double(magnitude)-qwen4_e4m3(below), high=double(qwen4_e4m3(above))-magnitude;
  if (above==1 || high<low) return above;
  if (low<high) return below;
  return (above&1u)==0 ? above : below;
}
}  // namespace

float qwen4_bf16(float x) {
  if (std::isnan(x)) return x;
  uint32_t bits=std::bit_cast<uint32_t>(x);
  bits+=0x7fffu+((bits>>16)&1u);
  return std::bit_cast<float>(bits&0xffff0000u);
}

float qwen4_e4m3(uint8_t byte) {
  const uint32_t exponent=(byte>>3)&15u, mantissa=byte&7u;
  if (exponent==15 && mantissa==7) return NAN;
  // Subnormals are mantissa * 2^-9, normals (8 + mantissa) * 2^(exponent - 10).
  const float magnitude=exponent==0 ? std::ldexp(float(mantissa),-9) : std::ldexp(float(8+mantissa),int(exponent)-10);
  return byte&0x80u ? -magnitude : magnitude;
}

uint8_t qwen4_e4m3_encode(float x) {
  if (std::isnan(x)) return 0x7F;
  const uint8_t sign=std::signbit(x) ? 0x80 : 0;
  const float magnitude=std::min(std::abs(x),448.f);
  uint8_t above=0;
  while (above<0x7E && qwen4_e4m3(above)<magnitude) ++above;
  if (above==0) return sign;
  const uint8_t below=uint8_t(above-1);
  const double low=double(magnitude)-qwen4_e4m3(below), high=double(qwen4_e4m3(above))-magnitude;
  if (high<low) return sign|above;
  if (low<high) return sign|below;
  return sign|((above&1u)==0 ? above : below);
}

float qwen4_e4m3_round(float x) { return qwen4_e4m3(qwen4_e4m3_encode(x)); }

Status qwen4_nvfp4_store(std::span<const float> row, std::span<uint8_t> out) {
  if (row.size()%16!=0 || out.size()!=qwen4_nvfp4_bytes(row.size())) return failure("NVFP4 row shape mismatch");
  std::fill(out.begin(),out.end(),uint8_t(0));
  for (size_t group=0;group<row.size()/16;++group) {
    const auto values=row.subspan(group*16,16);
    float amax=0;
    for (const float x:values) amax=std::max(amax,std::isnan(x) ? INFINITY : std::abs(x));
    const uint8_t scale=e4m3_nearest(std::clamp(amax*(1.f/6.f),0x1p-9f,448.f));
    out[row.size()/2+group]=amax<INFINITY ? scale : uint8_t(0x7F);
    const float s=qwen4_e4m3(scale);
    for (size_t i=0;i<16;++i) {
      // Every threshold is exact in FP32 (a scale has 4 significant bits); NaN compares false: code 0.
      const float a=std::abs(values[i]);
      const uint32_t code=uint32_t(a>.25f*s)+uint32_t(a>=.75f*s)+uint32_t(a>1.25f*s)+uint32_t(a>=1.75f*s)+
                          uint32_t(a>2.5f*s)+uint32_t(a>=3.5f*s)+uint32_t(a>5.f*s);
      const uint32_t nibble=code|(std::signbit(values[i]) ? 8u : 0u);
      out[group*8+i/2]|=uint8_t(nibble<<(4*(i&1)));
    }
  }
  return {};
}

Status qwen4_nvfp4_load(std::span<const uint8_t> in, std::span<float> row) {
  if (row.size()%16!=0 || in.size()!=qwen4_nvfp4_bytes(row.size())) return failure("NVFP4 row shape mismatch");
  static constexpr float e2m1[8]{0,.5f,1,1.5f,2,3,4,6};
  for (size_t i=0;i<row.size();++i) {
    const uint32_t nibble=(in[i/2]>>(4*(i&1)))&15u;
    const float value=e2m1[nibble&7u]*qwen4_e4m3(in[row.size()/2+i/16]);
    row[i]=nibble&8u ? -value : value;
  }
  return {};
}

Status qwen4_nvfp4_round(std::span<float> row) {
  for (float& x:row) x=qwen4_bf16(x);
  std::vector<uint8_t> packed(qwen4_nvfp4_bytes(row.size()));
  ZERO_CHECK(qwen4_nvfp4_store(row,packed));
  return qwen4_nvfp4_load(packed,row);
}
}  // namespace zero

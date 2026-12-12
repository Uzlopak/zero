#include "format/nvfp4_codec.hpp"

#include <cmath>
#include <cstdint>
#include <iostream>

namespace zero {
namespace { constexpr float kFp4[16]={0.0f,0.5f,1.0f,1.5f,2.0f,3.0f,4.0f,6.0f,-0.0f,-0.5f,-1.0f,-1.5f,-2.0f,-3.0f,-4.0f,-6.0f}; }

float nvfp4_scale(uint8_t encoded) {
  if (encoded == 127u) return 0.0f;
  const uint32_t exponent=(encoded>>3u)&15u,mantissa=encoded&7u;
  return exponent==0u?std::ldexp(float(mantissa),-9):
      std::ldexp(1.0f+float(mantissa)/8.0f,int(exponent)-7);
}

float nvfp4_value(const BlockNVFP4& block, uint32_t index) {
  index &= 63u;
  const uint32_t group = index / 16u;
  // Indices count coefficients. Each K16 payload is eight bytes: its low
  // nibble plane supplies the first K8 and its high plane the second K8.
  const uint32_t byte = group * 8u + (index & 7u);
  const uint8_t packed = block.qs[byte];
  const uint8_t nibble = (index & 8u) ? static_cast<uint8_t>(packed >> 4u)
                                      : static_cast<uint8_t>(packed & 0x0fu);
  return nvfp4_scale(block.scales[group]) * kFp4[nibble];
}

std::array<float, 64> nvfp4_decode_block(const BlockNVFP4& block) {
  std::array<float, 64> out{};
  for (uint32_t i = 0; i < 64; ++i) out[i] = nvfp4_value(block, i);
  return out;
}

bool nvfp4_codec_tests() {
  constexpr float expected_fp4[16] = {
      0.0f, 0.5f, 1.0f, 1.5f, 2.0f, 3.0f, 4.0f, 6.0f,
      -0.0f, -0.5f, -1.0f, -1.5f, -2.0f, -3.0f, -4.0f, -6.0f};
  const BlockNVFP4 block{{0x38, 0x40, 0x30, 0x48}, {
      0x10, 0x32, 0x54, 0x76, 0x98, 0xba, 0xdc, 0xfe,
      0x01, 0x23, 0x45, 0x67, 0x89, 0xab, 0xcd, 0xef,
      0xf0, 0xde, 0xbc, 0x9a, 0x78, 0x56, 0x34, 0x12,
      0xff, 0xee, 0xdd, 0xcc, 0xbb, 0xaa, 0x99, 0x88}};
  const float expected_scale[4] = {1.0f, 2.0f, 0.5f, 4.0f};
  const auto decoded = nvfp4_decode_block(block);
  for (uint32_t i = 0; i < 64; ++i) {
    const uint32_t group = i / 16u;
    const uint32_t byte = group * 8u + (i & 7u);
    const uint8_t packed = block.qs[byte];
    const uint32_t nibble = (i & 8u) ? packed >> 4u : packed & 0x0fu;
    const float expected = expected_scale[group] * expected_fp4[nibble];
    if (!std::isfinite(decoded[i]) || std::abs(decoded[i] - expected) > 1e-6f) {
      std::cerr << "nvfp4 CPU mismatch index=" << i << " actual=" << decoded[i]
                << " expected=" << expected << '\n';
      return false;
    }
  }
  if (nvfp4_value(block, 64) != decoded[0]) {
    std::cerr << "nvfp4 CPU wrap mismatch\n";
    return false;
  }
  if (nvfp4_scale(0x38) != 1.0f || nvfp4_scale(0x30) != 0.5f ||
      nvfp4_scale(0x40) != 2.0f || nvfp4_scale(0x48) != 4.0f ||
      nvfp4_scale(0) != 0.0f || nvfp4_scale(1) != 1.0f/512.0f ||
      nvfp4_scale(0x7e) != 448.0f || nvfp4_scale(0x7f) != 0.0f) {
    std::cerr << "nvfp4 CPU scale mismatch\n";
    return false;
  }
  return true;
}
}

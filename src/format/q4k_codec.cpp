#include "format/q4k_codec.hpp"

#include <bit>
#include <cstring>

namespace zero {
namespace {
float half_to_float(uint16_t bits) {
  const uint32_t sign = (bits >> 15u) & 1u;
  const uint32_t exponent = (bits >> 10u) & 0x1fu;
  const uint32_t fraction = bits & 0x3ffu;
  uint32_t result;
  if (exponent == 0) {
    if (fraction == 0) result = sign << 31u;
    else {
      uint32_t f = fraction;
      int e = -14;
      while ((f & 0x400u) == 0) { f <<= 1u; --e; }
      result = (sign << 31u) | (static_cast<uint32_t>(e + 127) << 23u) |
               ((f & 0x3ffu) << 13u);
    }
  } else if (exponent == 31) {
    result = (sign << 31u) | 0x7f800000u | (fraction << 13u);
  } else {
    result = (sign << 31u) | ((exponent + 112u) << 23u) | (fraction << 13u);
  }
  return std::bit_cast<float>(result);
}

void fields(const BlockQ4K& block, uint32_t group, uint8_t& scale, uint8_t& min) {
  if (group < 4) {
    scale = block.scales[group] & 63u;
    min = block.scales[group + 4] & 63u;
  } else {
    scale = (block.scales[group + 4] & 15u) | ((block.scales[group - 4] >> 6u) << 4u);
    min = (block.scales[group + 4] >> 4u) | ((block.scales[group] >> 6u) << 4u);
  }
}
} // namespace

Q4KDecoded decode_q4k(const BlockQ4K& block, uint32_t index) {
  index &= 255u;
  const uint32_t group = index / 32u;
  const uint32_t in_group = index % 32u;
  // Each 32-value group shares one packed q row; adjacent groups select its
  // low/high nibble. Scales/minima are six-bit fields, and index is in weights.
  const uint8_t packed = block.qs[(group / 2u) * 32u + in_group];
  const uint8_t q = (group & 1u) ? (packed >> 4u) : (packed & 0xfu);
  uint8_t scale, min;
  fields(block, group, scale, min);
  return {q, scale, min, half_to_float(block.d) * scale * q -
                              half_to_float(block.dmin) * min};
}

std::array<float, 256> decode_block(const BlockQ4K& block) {
  std::array<float, 256> result{};
  for (uint32_t i = 0; i < result.size(); ++i) result[i] = decode_q4k(block, i).value;
  return result;
}
} // namespace zero

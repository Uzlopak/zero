#include "format/q8_codec.hpp"

#include <bit>
#include <cmath>

namespace zero {
namespace {

constexpr std::size_t kBlockValues = 32;
constexpr std::size_t kScaleBytes = 2;
constexpr std::size_t kBlockBytes = kScaleBytes + kBlockValues;
constexpr std::size_t kValuesPerWord = 4;
constexpr std::size_t kBlockWords = kBlockValues / kValuesPerWord;

Result<std::size_t> block_count(std::size_t raw_size) {
  if (raw_size % kBlockBytes != 0)
    return failure("Q8_0 data contains a partial block");
  return raw_size / kBlockBytes;
}

Result<std::size_t> row_block_count(std::size_t raw_size, std::size_t values) {
  ZERO_ASSIGN(blocks, block_count(raw_size));
  if (values % kBlockValues != 0 || values / kBlockValues != blocks)
    return failure("Q8_0 row size does not match its value count");
  return blocks;
}

uint32_t scale_bits(const uint8_t* block) {
  // The little-endian FP16 scale occupies bytes 0–1, followed by 32 signed bytes.
  return uint32_t{block[0]} | (uint32_t{block[1]} << 8u);
}

float decode_scale(uint32_t bits) {
  const uint32_t sign = (bits & 0x8000u) << 16u;
  const uint32_t exponent = (bits >> 10u) & 0x1fu;
  const uint32_t fraction = bits & 0x3ffu;
  if (exponent == 0) {
    const float magnitude = std::ldexp(static_cast<float>(fraction), -24);
    return sign ? -magnitude : magnitude;
  }
  const uint32_t fp32_exponent = exponent == 31u ? 255u : exponent + 112u;
  return std::bit_cast<float>(sign | (fp32_exponent << 23u) | (fraction << 13u));
}

float decode_value(const uint8_t* block, std::size_t index, float scale) {
  return scale * static_cast<float>(std::bit_cast<int8_t>(block[kScaleBytes + index]));
}

} // namespace

Result<Q8PackedRows> pack_q8_rows(std::span<const uint8_t> raw) {
  ZERO_ASSIGN(blocks, block_count(raw.size()));
  Q8PackedRows packed;
  packed.payload.reserve(blocks * kBlockWords);
  packed.scales.resize((blocks + 1) / 2);
  for (std::size_t i = 0; i < blocks; ++i) {
    const uint8_t* block = raw.data() + i * kBlockBytes;
    // The flat block index selects the scale word and its low/high half.
    packed.scales[i / 2] |= scale_bits(block) << (16u * (i & 1u));
    const uint8_t* values = block + kScaleBytes;
    for (std::size_t j = 0; j < kBlockValues; j += kValuesPerWord) {
      packed.payload.push_back(uint32_t{values[j]} | (uint32_t{values[j + 1]} << 8u) |
                               (uint32_t{values[j + 2]} << 16u) |
                               (uint32_t{values[j + 3]} << 24u));
    }
  }
  return packed;
}

bool q8_scales_are_finite(std::span<const uint8_t> raw) {
  if (raw.size()%kBlockBytes) return false;
  for (size_t block=0;block<raw.size();block+=kBlockBytes)
    if ((scale_bits(raw.data()+block)&0x7c00u)==0x7c00u) return false;
  return true;
}

Result<std::size_t> q8_row_bytes(uint32_t k) {
  if (k % kBlockValues != 0)
    return failure("Q8_0 row width must be a multiple of 32");
  return k / kBlockValues * kBlockBytes;
}

Status q8_decode_row(std::span<const uint8_t> raw, std::span<float> output) {
  ZERO_ASSIGN(blocks, row_block_count(raw.size(), output.size()));
  for (std::size_t i = 0; i < blocks; ++i) {
    const uint8_t* block = raw.data() + i * kBlockBytes;
    const float scale = decode_scale(scale_bits(block));
    for (std::size_t j = 0; j < kBlockValues; ++j)
      output[i * kBlockValues + j] = decode_value(block, j, scale);
  }
  return {};
}

Result<float> q8_dot_row(std::span<const uint8_t> raw, std::span<const float> input) {
  ZERO_ASSIGN(blocks, row_block_count(raw.size(), input.size()));
  float sum = 0.0f;
  for (std::size_t i = 0; i < blocks; ++i) {
    const uint8_t* block = raw.data() + i * kBlockBytes;
    const float scale = decode_scale(scale_bits(block));
    for (std::size_t j = 0; j < kBlockValues; ++j)
      sum += decode_value(block, j, scale) * input[i * kBlockValues + j];
  }
  return sum;
}

} // namespace zero

#include "format/q8_codec.hpp"

#include <bit>
#include <cmath>
#include <cstring>

namespace zero {
namespace {

constexpr std::size_t kBlockValues = 32;
constexpr std::size_t kScaleBytes = 2;
constexpr std::size_t kBlockBytes = kScaleBytes + kBlockValues;
constexpr std::size_t kValuesPerWord = 4;
constexpr std::size_t kBlockWords = kBlockValues / kValuesPerWord;

Result<std::size_t> block_count(std::size_t raw_size) {
  if (raw_size == 0 || raw_size % kBlockBytes != 0)
    return failure("Q8_0 data is empty or contains a partial block");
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

// The blocks a row of a matrix of whole rows.
Result<std::size_t> row_blocks(std::size_t raw_size, std::size_t width) {
  ZERO_ASSIGN(blocks, block_count(raw_size));
  if (!width || width % kBlockValues != 0 || blocks % (width / kBlockValues) != 0)
    return failure("Q8_0 interleaving needs whole rows of whole blocks");
  return width / kBlockValues;
}

// The block of the matrix that lies at block `at` of its interleaved order, `row` blocks a row.
std::size_t interleaved_source(std::size_t at, std::size_t row, std::size_t rows) {
  const std::size_t first = at / row / 8 * 8, members = std::min<std::size_t>(8, rows - first), q = at - first * row;
  return (first + q % members) * row + q / members;
}

} // namespace

Status pack_q8_interleaved_payload(std::span<const uint8_t> raw, std::size_t width, std::size_t first,
                                   std::span<uint8_t> out) {
  ZERO_ASSIGN(row, row_blocks(raw.size(), width));
  const std::size_t blocks = raw.size() / kBlockBytes, count = out.size() / kBlockValues;
  if (out.size() % kBlockValues != 0 || first > blocks || count > blocks - first)
    return failure("Q8_0 interleaved payload does not fit its blocks");
  for (std::size_t i = 0; i < count; ++i)
    std::memcpy(out.data() + i * kBlockValues,
                raw.data() + interleaved_source(first + i, row, blocks / row) * kBlockBytes + kScaleBytes, kBlockValues);
  return {};
}

Result<Q8PackedRows> pack_q8_interleaved(std::span<const uint8_t> raw, std::size_t width) {
  ZERO_CHECK(row_blocks(raw.size(), width));
  const std::size_t blocks = raw.size() / kBlockBytes;
  Q8PackedRows packed;
  packed.payload.resize(blocks * kBlockWords);
  packed.scales.resize((blocks + 1) / 2);
  ZERO_CHECK(pack_q8_interleaved_payload(raw, width, 0,
      {reinterpret_cast<uint8_t*>(packed.payload.data()), packed.payload.size() * 4}));
  ZERO_CHECK(pack_q8_scales(raw, {reinterpret_cast<uint8_t*>(packed.scales.data()), packed.scales.size() * 4}));
  return packed;
}

Status pack_q8_payload(std::span<const uint8_t> raw, std::span<uint8_t> out) {
  ZERO_ASSIGN(blocks, block_count(raw.size()));
  if (out.size() != blocks * kBlockWords * 4) return failure("Q8_0 payload does not fit its blocks");
  // Words are the values' bytes in order, so a block is its values without the scale.
  for (std::size_t i = 0; i < blocks; ++i)
    std::memcpy(out.data() + i * kBlockValues, raw.data() + i * kBlockBytes + kScaleBytes, kBlockValues);
  return {};
}

Status pack_q8_scales(std::span<const uint8_t> raw, std::span<uint8_t> out) {
  ZERO_ASSIGN(blocks, block_count(raw.size()));
  if (out.size() != (blocks + 1) / 2 * 4) return failure("Q8_0 scales do not fit their blocks");
  for (std::size_t i = 0; i < blocks; i += 2) {
    // The flat block index selects the scale word and its low/high half.
    uint32_t word = scale_bits(raw.data() + i * kBlockBytes);
    if (i + 1 < blocks) word |= scale_bits(raw.data() + (i + 1) * kBlockBytes) << 16u;
    std::memcpy(out.data() + i / 2 * 4, &word, 4);
  }
  return {};
}

Result<Q8PackedRows> pack_q8_rows(std::span<const uint8_t> raw) {
  ZERO_ASSIGN(blocks, block_count(raw.size()));
  Q8PackedRows packed;
  packed.payload.resize(blocks * kBlockWords);
  packed.scales.resize((blocks + 1) / 2);
  ZERO_CHECK(pack_q8_payload(raw, {reinterpret_cast<uint8_t*>(packed.payload.data()), packed.payload.size() * 4}));
  ZERO_CHECK(pack_q8_scales(raw, {reinterpret_cast<uint8_t*>(packed.scales.data()), packed.scales.size() * 4}));
  return packed;
}

namespace {
// Blocks a row of whole eight-row tiles, checked against the output size at `block_bytes` each.
Result<std::size_t> tiled_row_blocks(std::size_t raw_size, std::size_t width, std::size_t out_size, std::size_t block_bytes) {
  ZERO_ASSIGN(blocks, block_count(raw_size));
  const std::size_t row = width / kBlockValues;
  if (!width || width % 256 != 0 || blocks % row != 0 || blocks / row % 8 != 0)
    return failure("Q8_0 tiles need a width of whole 256 values and a multiple of eight rows");
  if (out_size != blocks * block_bytes) return failure("Q8_0 tiles do not fit their blocks");
  return row;
}
} // namespace

Status pack_q8_tiled_payload(std::span<const uint8_t> raw, std::size_t width, std::span<uint8_t> out) {
  ZERO_ASSIGN(row, tiled_row_blocks(raw.size(), width, out.size(), kBlockValues));
  for (std::size_t i = 0; i < raw.size() / kBlockBytes; ++i) {
    const std::size_t r = i / row, b = i % row;
    std::memcpy(out.data() + r / 8 * 8 * width + b / 4 * 1024 + r % 8 * 128 + b % 4 * kBlockValues,
                raw.data() + i * kBlockBytes + kScaleBytes, kBlockValues);
  }
  return {};
}

Status pack_q8_tiled_scales(std::span<const uint8_t> raw, std::size_t width, std::span<uint8_t> out) {
  ZERO_ASSIGN(row, tiled_row_blocks(raw.size(), width, out.size(), kScaleBytes));
  for (std::size_t i = 0; i < raw.size() / kBlockBytes; ++i) {
    const std::size_t r = i / row, b = i % row;
    std::memcpy(out.data() + r / 8 * 8 * row * kScaleBytes + b / 8 * 128 + r % 8 * 16 + b % 8 * kScaleBytes,
                raw.data() + i * kBlockBytes, kScaleBytes);
  }
  return {};
}

Result<Q8PackedRows> pack_q8_tiles(std::span<const uint8_t> raw, std::size_t width) {
  ZERO_ASSIGN(blocks, block_count(raw.size()));
  Q8PackedRows packed;
  packed.payload.resize(blocks * kBlockWords);
  packed.scales.resize((blocks + 1) / 2);
  ZERO_CHECK(pack_q8_tiled_payload(raw, width, {reinterpret_cast<uint8_t*>(packed.payload.data()), packed.payload.size() * 4}));
  ZERO_CHECK(pack_q8_tiled_scales(raw, width, {reinterpret_cast<uint8_t*>(packed.scales.data()), packed.scales.size() * 4}));
  return packed;
}

Result<std::size_t> q8_row_bytes(uint32_t k) {
  if (k == 0 || k % kBlockValues != 0)
    return failure("Q8_0 row width must be a positive multiple of 32");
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

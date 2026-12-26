#include "format/q8_codec.hpp"
#include "format/fp16.hpp"

#include <algorithm>
#include <bit>
#include <cstring>

namespace zero {
namespace {

constexpr std::size_t kValuesPerWord = 4;
constexpr std::size_t kBlockWords = kQ8BlockValues / kValuesPerWord;
// Rows that take turns in the interleaved order and make a tile.
constexpr std::size_t kGroupRows = 8;
// A tile holds a row's values in pieces of four blocks (128 values) and its scales in pieces of eight (256 values).
constexpr std::size_t kPieceBlocks = 4, kScalePieceBlocks = 8, kTileWidth = kScalePieceBlocks * kQ8BlockValues;

Result<std::size_t> block_count(std::size_t raw_size) {
  if (raw_size == 0 || raw_size % kQ8BlockBytes != 0)
    return failure("Q8_0 data is empty or contains a partial block");
  return raw_size / kQ8BlockBytes;
}

Result<std::size_t> row_block_count(std::size_t raw_size, std::size_t values) {
  ZERO_ASSIGN(blocks, block_count(raw_size));
  if (values % kQ8BlockValues != 0 || values / kQ8BlockValues != blocks)
    return failure("Q8_0 row size does not match its value count");
  return blocks;
}

uint32_t scale_bits(const uint8_t* block) {
  // The little-endian FP16 scale occupies bytes 0–1, followed by 32 signed bytes.
  return uint32_t{block[0]} | (uint32_t{block[1]} << 8u);
}

float block_scale(const uint8_t* block) { return fp16_value(uint16_t(scale_bits(block))); }

float decode_value(const uint8_t* block, std::size_t index, float scale) {
  return scale * static_cast<float>(std::bit_cast<int8_t>(block[kQ8ScaleBytes + index]));
}

// The blocks a row of a matrix of whole rows.
Result<std::size_t> row_blocks(std::size_t raw_size, std::size_t width) {
  ZERO_ASSIGN(blocks, block_count(raw_size));
  if (!width || width % kQ8BlockValues != 0 || blocks % (width / kQ8BlockValues) != 0)
    return failure("Q8_0 interleaving needs whole rows of whole blocks");
  return width / kQ8BlockValues;
}

// The block of the matrix that lies at block `at` of its interleaved order, `row` blocks a row.
std::size_t interleaved_source(std::size_t at, std::size_t row, std::size_t rows) {
  const std::size_t first = at / row / kGroupRows * kGroupRows, members = std::min(kGroupRows, rows - first),
                    q = at - first * row;
  return (first + q % members) * row + q / members;
}

std::span<uint8_t> bytes_of(std::vector<uint32_t>& words) {
  return {reinterpret_cast<uint8_t*>(words.data()), words.size() * sizeof(uint32_t)};
}

// Room for both halves of `blocks` packed blocks.
Q8PackedRows packed_rows(std::size_t blocks) {
  return {std::vector<uint32_t>(blocks * kBlockWords), std::vector<uint32_t>((blocks + 1) / 2)};
}

} // namespace

Status pack_q8_interleaved_payload(std::span<const uint8_t> raw, std::size_t width, std::size_t first,
                                   std::span<uint8_t> out) {
  ZERO_ASSIGN(row, row_blocks(raw.size(), width));
  const std::size_t blocks = raw.size() / kQ8BlockBytes, count = out.size() / kQ8BlockValues;
  if (out.size() % kQ8BlockValues != 0 || first > blocks || count > blocks - first)
    return failure("Q8_0 interleaved payload does not fit its blocks");
  for (std::size_t i = 0; i < count; ++i)
    std::memcpy(out.data() + i * kQ8BlockValues,
                raw.data() + interleaved_source(first + i, row, blocks / row) * kQ8BlockBytes + kQ8ScaleBytes, kQ8BlockValues);
  return {};
}

Result<Q8PackedRows> pack_q8_interleaved(std::span<const uint8_t> raw, std::size_t width) {
  ZERO_CHECK(row_blocks(raw.size(), width));
  const std::size_t blocks = raw.size() / kQ8BlockBytes;
  Q8PackedRows packed = packed_rows(blocks);
  ZERO_CHECK(pack_q8_interleaved_payload(raw, width, 0, bytes_of(packed.payload)));
  ZERO_CHECK(pack_q8_scales(raw, bytes_of(packed.scales)));
  return packed;
}

Status pack_q8_payload(std::span<const uint8_t> raw, std::span<uint8_t> out) {
  ZERO_ASSIGN(blocks, block_count(raw.size()));
  if (out.size() != blocks * kBlockWords * 4) return failure("Q8_0 payload does not fit its blocks");
  // Words are the values' bytes in order, so a block is its values without the scale.
  for (std::size_t i = 0; i < blocks; ++i)
    std::memcpy(out.data() + i * kQ8BlockValues, raw.data() + i * kQ8BlockBytes + kQ8ScaleBytes, kQ8BlockValues);
  return {};
}

Status pack_q8_scales(std::span<const uint8_t> raw, std::span<uint8_t> out) {
  ZERO_ASSIGN(blocks, block_count(raw.size()));
  if (out.size() != (blocks + 1) / 2 * 4) return failure("Q8_0 scales do not fit their blocks");
  for (std::size_t i = 0; i < blocks; i += 2) {
    // The flat block index selects the scale word and its low/high half.
    uint32_t word = scale_bits(raw.data() + i * kQ8BlockBytes);
    if (i + 1 < blocks) word |= scale_bits(raw.data() + (i + 1) * kQ8BlockBytes) << 16u;
    std::memcpy(out.data() + i / 2 * 4, &word, 4);
  }
  return {};
}

Result<Q8PackedRows> pack_q8_rows(std::span<const uint8_t> raw) {
  ZERO_ASSIGN(blocks, block_count(raw.size()));
  Q8PackedRows packed = packed_rows(blocks);
  ZERO_CHECK(pack_q8_payload(raw, bytes_of(packed.payload)));
  ZERO_CHECK(pack_q8_scales(raw, bytes_of(packed.scales)));
  return packed;
}

namespace {
// Blocks a row of whole eight-row tiles, checked against the output size at `block_bytes` each.
Result<std::size_t> tiled_row_blocks(std::size_t raw_size, std::size_t width, std::size_t out_size, std::size_t block_bytes) {
  ZERO_ASSIGN(blocks, block_count(raw_size));
  const std::size_t row = width / kQ8BlockValues;
  if (!width || width % kTileWidth != 0 || blocks % row != 0 || blocks / row % kGroupRows != 0)
    return failure("Q8_0 tiles need a width of whole 256 values and a multiple of eight rows");
  if (out_size != blocks * block_bytes) return failure("Q8_0 tiles do not fit their blocks");
  return row;
}
} // namespace

Status pack_q8_tiled_payload(std::span<const uint8_t> raw, std::size_t width, std::span<uint8_t> out) {
  ZERO_ASSIGN(row, tiled_row_blocks(raw.size(), width, out.size(), kQ8BlockValues));
  for (std::size_t i = 0; i < raw.size() / kQ8BlockBytes; ++i) {
    const std::size_t r = i / row, b = i % row;
    // Tile, then piece, then row within the tile.
    const std::size_t at = r / kGroupRows * kGroupRows * row + b / kPieceBlocks * kGroupRows * kPieceBlocks +
                           r % kGroupRows * kPieceBlocks + b % kPieceBlocks;
    std::memcpy(out.data() + at * kQ8BlockValues, raw.data() + i * kQ8BlockBytes + kQ8ScaleBytes, kQ8BlockValues);
  }
  return {};
}

Status pack_q8_tiled_scales(std::span<const uint8_t> raw, std::size_t width, std::span<uint8_t> out) {
  ZERO_ASSIGN(row, tiled_row_blocks(raw.size(), width, out.size(), kQ8ScaleBytes));
  for (std::size_t i = 0; i < raw.size() / kQ8BlockBytes; ++i) {
    const std::size_t r = i / row, b = i % row;
    const std::size_t at = r / kGroupRows * kGroupRows * row + b / kScalePieceBlocks * kGroupRows * kScalePieceBlocks +
                           r % kGroupRows * kScalePieceBlocks + b % kScalePieceBlocks;
    std::memcpy(out.data() + at * kQ8ScaleBytes, raw.data() + i * kQ8BlockBytes, kQ8ScaleBytes);
  }
  return {};
}

Result<Q8PackedRows> pack_q8_tiles(std::span<const uint8_t> raw, std::size_t width) {
  ZERO_ASSIGN(blocks, block_count(raw.size()));
  Q8PackedRows packed = packed_rows(blocks);
  ZERO_CHECK(pack_q8_tiled_payload(raw, width, bytes_of(packed.payload)));
  ZERO_CHECK(pack_q8_tiled_scales(raw, width, bytes_of(packed.scales)));
  return packed;
}

Result<std::size_t> q8_row_bytes(uint32_t k) {
  if (k == 0 || k % kQ8BlockValues != 0)
    return failure("Q8_0 row width must be a positive multiple of 32");
  return k / kQ8BlockValues * kQ8BlockBytes;
}

Status q8_decode_row(std::span<const uint8_t> raw, std::span<float> output) {
  ZERO_ASSIGN(blocks, row_block_count(raw.size(), output.size()));
  for (std::size_t i = 0; i < blocks; ++i) {
    const uint8_t* block = raw.data() + i * kQ8BlockBytes;
    const float scale = block_scale(block);
    for (std::size_t j = 0; j < kQ8BlockValues; ++j)
      output[i * kQ8BlockValues + j] = decode_value(block, j, scale);
  }
  return {};
}

Result<float> q8_dot_row(std::span<const uint8_t> raw, std::span<const float> input) {
  ZERO_ASSIGN(blocks, row_block_count(raw.size(), input.size()));
  float sum = 0.0f;
  for (std::size_t i = 0; i < blocks; ++i) {
    const uint8_t* block = raw.data() + i * kQ8BlockBytes;
    const float scale = block_scale(block);
    for (std::size_t j = 0; j < kQ8BlockValues; ++j)
      sum += decode_value(block, j, scale) * input[i * kQ8BlockValues + j];
  }
  return sum;
}

} // namespace zero

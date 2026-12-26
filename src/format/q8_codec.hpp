#pragma once
#include "core/status.hpp"

#include <cstddef>
#include <cstdint>
#include <span>
#include <vector>

namespace zero {

// A Q8_0 block: a little-endian FP16 scale, then 32 signed bytes.
inline constexpr std::size_t kQ8BlockValues=32, kQ8ScaleBytes=2, kQ8BlockBytes=kQ8ScaleBytes+kQ8BlockValues;

struct Q8PackedRows {
  std::vector<uint32_t> payload;
  std::vector<uint32_t> scales;
};

// Pack complete 34-byte blocks. Scale pairs can span row boundaries.
[[nodiscard]] Result<Q8PackedRows> pack_q8_rows(std::span<const uint8_t> raw);
// The two halves of it, into the caller's memory: 32 payload bytes per block, and one little-endian u32
// of scales per two blocks (the last holds one of an odd count). A run of an even number of blocks can be
// packed apart from the rest.
[[nodiscard]] Status pack_q8_payload(std::span<const uint8_t> raw, std::span<uint8_t> out);
[[nodiscard]] Status pack_q8_scales(std::span<const uint8_t> raw, std::span<uint8_t> out);

// The hyper-connection down matrices (hc_down_*): rows 8g..8g+7, n of them (the last group may hold fewer than eight),
// take turns block by block in the payload, so that a thread reads its rows' 32 bytes of a block as one piece. Block b
// of row r, of B blocks a row, is payload block 8g*B + b*n + (r - 8g). The scales stay in the order of pack_q8_rows.
[[nodiscard]] Result<Q8PackedRows> pack_q8_interleaved(std::span<const uint8_t> raw, std::size_t width);
// The payload a piece at a time, from the whole matrix: `first` is the block at which `out` begins.
[[nodiscard]] Status pack_q8_interleaved_payload(std::span<const uint8_t> raw, std::size_t width, std::size_t first,
                                                 std::span<uint8_t> out);
// Row widths are multiples of 32. Decode and dot spans describe one exact row.
// The trunk's projections and the head's up matrix (dense_proj_q8, _m8, gdn_proj, gdn_rates, dense_q5k_gdn and
// q8_xmx_*): eight rows form a tile, so a thread that needs them reads contiguous bytes. Piece j of row l, 128 values,
// is at 1024*j + 128*l of the tile's 8*width bytes. Its scales come in pieces of eight (256 values): piece s of row l at
// 128*s + 16*l of the tile's width/2 bytes. Sizes are unchanged; width is a multiple of 256, the rows a multiple of 8.
// (The down matrices have another order, pack_q8_interleaved below.)
[[nodiscard]] Result<Q8PackedRows> pack_q8_tiles(std::span<const uint8_t> raw, std::size_t width);
[[nodiscard]] Status pack_q8_tiled_payload(std::span<const uint8_t> raw, std::size_t width, std::span<uint8_t> out);
[[nodiscard]] Status pack_q8_tiled_scales(std::span<const uint8_t> raw, std::size_t width, std::span<uint8_t> out);
[[nodiscard]] Result<std::size_t> q8_row_bytes(uint32_t k);
[[nodiscard]] Status q8_decode_row(std::span<const uint8_t> raw, std::span<float> output);
[[nodiscard]] Result<float> q8_dot_row(std::span<const uint8_t> raw, std::span<const float> input);

} // namespace zero

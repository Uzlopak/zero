#pragma once
// The DiT's Q4_K, Q5_K and Q8_0 weights in the order of dit_proj, dit_heads and dit_swiglu.
#include "core/status.hpp"
#include "qwen-image/config.hpp"
#include <cstdint>
#include <span>
#include <vector>

namespace zero::qwen_image {
// Per 64 rows and 32 columns: for each 8 rows four registers of eight dwords, a dword a row, with eight nibbles each,
// then for each 8 rows step[8] and -minimum[8] as floats, and for Q5_K a register of fifth bits for each 8 rows.
// Q4_K nibbles lie in the order dpasw takes as u4: nibble i of register q is column 8q + i. Q5_K has to be widened to add
// the fifth bits: its low nibbles are columns 4q..4q+3 and its high ones 4q+16..4q+19; bit e of byte b is column 4e + b.
// Q8_0, in the order the kernels load it: rows 0-31, their 32 scales as floats, then rows 32-63 and theirs. Each 8 rows are
// eight registers of eight dwords, a dword a row: dword 8q + l holds columns 4q..4q+3 of row l.
struct TiledWeight {
  uint32_t rows{}, columns{};
  GgufType type{GgufType::Q4_K};
  std::vector<uint32_t> words;
};
// What was written into the caller's memory.
struct TiledShape {
  uint32_t rows{}, columns{};
  GgufType type{GgufType::Q4_K};
  size_t word_count{};
};
// Words the tiles of `parts` matrices of this one's shape take; 0 for a type the kernels do not take.
[[nodiscard]] size_t tiled_words(const Matrix&, size_t parts=1);
// The matrices one below the other: q, k and v for dit_heads. Same type and width, rows a multiple of 64. Written to the
// front of `out`, which may be host memory the GPU copies from.
[[nodiscard]] Result<TiledShape> tile_weight(std::span<const Matrix* const>, std::span<uint32_t> out);
[[nodiscard]] Result<TiledWeight> tile_weight(std::span<const Matrix* const>);
// Each 64 rows are 32 gate rows and the 32 up rows of the same channels, for dit_swiglu. The matrix holds all gates first.
[[nodiscard]] Result<TiledShape> tile_gate_up(const Matrix&, std::span<uint32_t> out);
[[nodiscard]] Result<TiledWeight> tile_gate_up(const Matrix&);
// Q8_0 rows for text_gemm: per 16 rows and 32 columns the rows' scales as floats, then for rows 0-7 and then 8-15 dword
// d * 8 + l = columns 4d..4d+3 of row l. Written to the front of `out`, which may be host memory the GPU copies from; returns
// the words written.
[[nodiscard]] Result<size_t> tile_q8(const Matrix&, std::span<uint32_t> out);
}

#pragma once
// Undoes pack_q8_tiles (src/format/q8_codec.hpp) for the references, written apart from it on purpose: eight rows of
// `width` int8 weights share 8 * width bytes, where value c of row l sits at 1024*(c/128) + 128*l + c%128, and their
// FP16 scales share width/2 bytes, where scale b of row l sits at 128*(b/8) + 16*l + 2*(b%8).
#include <cstddef>
#include <span>
#include <vector>

namespace zero {
// The first `rows` rows in order. `tiled` holds whole tiles: at least studio_q8_stored(rows) * width bytes.
inline size_t studio_q8_stored(size_t rows) { return (rows+7)/8*8; }

inline std::vector<char> studio_q8_rows(std::span<const char> tiled, size_t rows, size_t width) {
  std::vector<char> out(rows*width);
  for (size_t at=0;at<out.size();++at) {
    const size_t row=at/width, c=at%width;
    out[at]=tiled[row/8*8*width+c/128*1024+row%8*128+c%128];
  }
  return out;
}

// The same for the scales, one per 32 weights: at least studio_q8_stored(rows) * width / 16 bytes.
inline std::vector<char> studio_q8_row_scales(std::span<const char> tiled, size_t rows, size_t width) {
  const size_t bytes=width/16;
  std::vector<char> out(rows*bytes);
  for (size_t at=0;at<out.size();++at) {
    const size_t row=at/bytes, c=at%bytes;
    out[at]=tiled[row/8*8*bytes+c/16*128+row%8*16+c%16];
  }
  return out;
}
}

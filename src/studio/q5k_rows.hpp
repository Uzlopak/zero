#pragma once
// Undoes qwen4_ze_interleave_q5k (src/layers/dense.hpp) for the references, written apart from it on purpose: eight rows
// share each 1408-byte block, and byte i of row l's 176 sits at 16*l + i (header), 128 + 32*l + i - 16 (fifth bits)
// or 384 + 32*l + i - 48 plus 224 more for every 32-byte nibble piece passed.
#include <cstddef>
#include <span>
#include <vector>

namespace zero {
// `rows` is a multiple of 8 and `mixed` holds at least rows * blocks * 176 bytes.
inline std::vector<char> studio_q5k_rows(std::span<const char> mixed, size_t rows, size_t blocks) {
  std::vector<char> out(rows*blocks*176);
  for (size_t at=0;at<out.size();++at) {
    const size_t i=at%176, b=at/176%blocks, row=at/176/blocks, lane=row%8;
    size_t from=i<16?16*lane+i:128+32*lane+i-16;
    if (i>=48) from=384+32*lane+(i-48)+(i-48)/32*224;
    out[at]=mixed[(row/8*blocks+b)*1408+from];
  }
  return out;
}
}

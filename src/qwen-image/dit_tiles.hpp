#pragma once
// The DiT's Q4_K and Q5_K weights in dit_gemm's order.
#include "core/status.hpp"
#include "qwen-image/config.hpp"
#include <cstdint>
#include <vector>

namespace zero::qwen_image {
// Rows are taken eight at a time (a multiple of eight of them), and each block of 256 weights is stored with the
// eight rows' dwords interleaved: dword d * 8 + l is dword d of row l's block. Nothing else changes.
struct TiledWeight {
  uint32_t rows{}, columns{};
  bool five{};  // Q5_K
  std::vector<uint32_t> words;
};
[[nodiscard]] Result<TiledWeight> tile_weight(const Matrix&);
}

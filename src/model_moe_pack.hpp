#pragma once
#include <cstddef>
#include <cstdint>
#include <cstring>
#include <span>

namespace zero {
inline uint32_t pack_alternate_nibbles(uint64_t bytes) {
  uint64_t x = bytes & 0x0f0f0f0f0f0f0f0full;
  x = (x | (x >> 4)) & 0x00ff00ff00ff00ffull;
  x = (x | (x >> 8)) & 0x0000ffff0000ffffull;
  return uint32_t(x | (x >> 16));
}

inline void pack_xmx_nvfp4(std::span<const uint8_t> raw, uint8_t* dst, uint32_t rows,
                           uint32_t blocks, uint32_t experts, bool gate) {
  const uint32_t tile_rows = gate ? 4 : 8;
  for (uint32_t e = 0; e < experts; ++e) {
    const size_t first = size_t(e) * rows * (gate ? 2 : 1);
    for (uint32_t tile = 0; tile < rows; tile += tile_rows) {
      for (uint32_t k = 0; k < blocks; ++k, dst += 288) {
        for (uint32_t c = 0; c < 8; ++c) {
          const size_t row = first + tile + (c % tile_rows) + (c / tile_rows) * rows;
          const auto* source = raw.data() + (row * blocks + k) * 36;
          std::memcpy(dst + c * 4, source, 4);
          // Each K16 originally stores the low eight values in the low
          // nibbles. Interleave adjacent values for the matrix B lanes.
          for (uint32_t g = 0; g < 4; ++g) {
            uint64_t original;
            std::memcpy(&original, source + 4 + g * 8, 8);
            const uint64_t packed = uint64_t(pack_alternate_nibbles(original)) |
                                    (uint64_t(pack_alternate_nibbles(original >> 4)) << 32);
            std::memcpy(dst + 32 + g * 64 + c * 8, &packed, 8);
          }
        }
      }
    }
  }
}
}

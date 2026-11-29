#pragma once

#include "nvfp4_codec.hpp"

#include <cstddef>
#include <cstdint>
#include <cstring>
#include <span>

namespace zero {

enum class Nvfp4PanelLayout { interleaved, split_k16, split_k32 };

struct PhaseWeightPacking {
  size_t payload_bytes;
  size_t header_offset;
  size_t header_bytes;

  size_t bytes() const { return header_offset + (header_bytes ? header_bytes : payload_bytes); }
};

inline PhaseWeightPacking phase_weight_packing(size_t raw_bytes, size_t alignment,
                                               Nvfp4PanelLayout layout) {
  if (layout == Nvfp4PanelLayout::interleaved) return {raw_bytes, 0, 0};
  const size_t blocks = raw_bytes / sizeof(BlockNVFP4);
  const size_t payload = blocks * 32;
  return {payload, (payload + alignment - 1) / alignment * alignment, blocks * 4};
}

inline void pack_phase_weights(std::span<const uint8_t> source, std::span<uint8_t> destination,
                               PhaseWeightPacking packing, Nvfp4PanelLayout layout,
                               uint32_t experts, uint32_t rows, uint32_t blocks_per_row,
                               bool gate_up) {
  const uint32_t tile_rows = gate_up ? 4 : 8;
  size_t tile_block = 0;
  for (uint32_t expert = 0; expert < experts; ++expert) {
    const size_t first_row = size_t(expert) * rows * (gate_up ? 2 : 1);
    for (uint32_t tile = 0; tile < rows; tile += tile_rows) {
      for (uint32_t block = 0; block < blocks_per_row; ++block, ++tile_block) {
        // Eight columns contribute one four-byte header and 32 payload
        // bytes apiece. Split tiles occupy four aligned 64-byte lines.
        const size_t header_base = packing.header_bytes ? packing.header_offset + tile_block * 32
                                                        : tile_block * 288;
        const size_t payload_base = packing.header_bytes ? tile_block * 256 : header_base + 32;
        for (uint32_t col = 0; col < 8; ++col) {
          const size_t row = first_row + tile + col % tile_rows + col / tile_rows * rows;
          const auto* raw = source.data() + (row * blocks_per_row + block) * sizeof(BlockNVFP4);
          std::memcpy(destination.data() + header_base + col * 4, raw, 4);
          for (uint32_t group = 0; group < 4; ++group) {
            // K32 gives one column both K16 panels in one 16-byte load.
            const uint32_t offset = layout == Nvfp4PanelLayout::split_k32 ?
                (group / 2) * 128 + col * 16 + (group % 2) * 8 : group * 64 + col * 8;
            std::memcpy(destination.data() + payload_base + offset, raw + 4 + group * 8, 8);
          }
        }
      }
    }
  }
}

} // namespace zero

#include "nvfp4_phase_pack.hpp"
#include "nvfp4_codec.hpp"

#include <algorithm>
#include <array>
#include <bit>
#include <cmath>
#include <iostream>
#include <vector>

namespace {

bool parity(bool gate_up, zero::Nvfp4PanelLayout format) {
  const bool split = format != zero::Nvfp4PanelLayout::interleaved;
  const bool paired = format == zero::Nvfp4PanelLayout::split_k32;
  constexpr unsigned experts = 3, rows = 16, blocks = 3;
  const unsigned projections = gate_up ? 2 : 1;
  const unsigned tile_rows = gate_up ? 4 : 8;
  const size_t count = experts * projections * rows * blocks;
  std::vector<uint8_t> raw(count * 36);
  for (size_t block = 0; block < count; ++block) {
    for (unsigned group = 0; group < 4; ++group)
      raw[block * 36 + group] = uint8_t((block * 5 + group) % 9 == 0 ? 0 : 119 + (block + group * 3) % 15);
    for (unsigned byte = 0; byte < 32; ++byte)
      raw[block * 36 + 4 + byte] = (block * 37 + byte * 73 + byte / 3) & 255;
  }
  constexpr size_t alignment = 4096;
  const auto layout = zero::phase_weight_packing(raw.size(), alignment, format);
  if (split ? layout.payload_bytes != count * 32 || layout.header_bytes != count * 4 ||
              layout.header_offset != (layout.payload_bytes + alignment - 1) / alignment * alignment
            : layout.bytes() != raw.size() || layout.header_bytes || layout.header_offset)
    return false;
  std::vector<uint8_t> buffer(layout.bytes(), 0xee);
  zero::pack_phase_weights(raw, buffer, layout, format, experts, rows, blocks, gate_up);
  if (split && !std::ranges::all_of(std::span(buffer).subspan(layout.payload_bytes,layout.header_offset-layout.payload_bytes),
                                  [](uint8_t value) { return value == 0xee; }))
    return false;

  float error = 0;
  for (size_t row = 0; row < experts * projections * rows; ++row) {
    const size_t expert = row / (projections * rows);
    const size_t within_expert = row % (projections * rows);
    const size_t col = within_expert % tile_rows + within_expert / rows * tile_rows;
    const size_t tile = expert * (rows / tile_rows) + (within_expert % rows) / tile_rows;
    for (unsigned block = 0; block < blocks; ++block) {
      const size_t record = tile * blocks + block;
      const size_t header = split ? layout.header_offset + record * 32 : record * 288;
      const size_t payload = split ? record * 256 : header + 32;
      std::array<uint8_t, 36> reconstructed{};
      for (unsigned group = 0; group < 4; ++group) {
        reconstructed[group] = buffer[header + col * 4 + group];
        for (unsigned i = 0; i < 8; ++i) {
          const size_t offset = paired ? (group & 2u) * 64 + col * 16 + (group & 1u) * 8 + i
                                       : group * 64 + col * 8 + i;
          reconstructed[4 + group * 8 + i] = buffer[payload + offset];
        }
      }
      std::array<uint8_t, 36> original{};
      std::copy_n(raw.data() + (row * blocks + block) * 36, 36, original.begin());
      if (original != reconstructed) return false;
      const auto a = zero::nvfp4_decode_block(std::bit_cast<zero::BlockNVFP4>(original));
      const auto b = zero::nvfp4_decode_block(std::bit_cast<zero::BlockNVFP4>(reconstructed));
      for (unsigned k = 0; k < 64; ++k)
        error = std::max(error, std::abs(a[k] - b[k]));
    }
  }
  std::cout << "pack parity gate_up=" << gate_up << " layout=" << static_cast<int>(format) << " max_abs_err=" << error << '\n';
  return error < 1e-5f;
}

} // namespace

int main() {
  using zero::Nvfp4PanelLayout;
  for (auto layout : {Nvfp4PanelLayout::interleaved, Nvfp4PanelLayout::split_k16,
                      Nvfp4PanelLayout::split_k32}) {
    if (!parity(false, layout) || !parity(true, layout)) return 1;
  }
  return 0;
}

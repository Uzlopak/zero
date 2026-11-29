#pragma once

#include <cstddef>
#include <cstdint>
#include <span>
#include <vector>

namespace zero {

struct Q8PackedRows {
  std::vector<uint32_t> payload;
  std::vector<uint32_t> scales;
};

// Pack complete 34-byte blocks. Scale pairs can span row boundaries.
Q8PackedRows pack_q8_rows(std::span<const uint8_t> raw);

// Row widths are multiples of 32. Decode and dot spans describe one exact row.
std::size_t q8_row_bytes(uint32_t k);
void q8_decode_row(std::span<const uint8_t> raw, std::span<float> output);
float q8_dot_row(std::span<const uint8_t> raw, std::span<const float> input);

} // namespace zero

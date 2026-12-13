#pragma once
#include "core/status.hpp"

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
[[nodiscard]] Result<Q8PackedRows> pack_q8_rows(std::span<const uint8_t> raw);
// The two halves of it, into the caller's memory: 32 payload bytes per block, and one little-endian u32
// of scales per two blocks (the last holds one of an odd count). A run of an even number of blocks can be
// packed apart from the rest.
[[nodiscard]] Status pack_q8_payload(std::span<const uint8_t> raw, std::span<uint8_t> out);
[[nodiscard]] Status pack_q8_scales(std::span<const uint8_t> raw, std::span<uint8_t> out);

// Row widths are multiples of 32. Decode and dot spans describe one exact row.
[[nodiscard]] Result<std::size_t> q8_row_bytes(uint32_t k);
[[nodiscard]] Status q8_decode_row(std::span<const uint8_t> raw, std::span<float> output);
[[nodiscard]] Result<float> q8_dot_row(std::span<const uint8_t> raw, std::span<const float> input);

} // namespace zero

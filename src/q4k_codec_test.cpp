#include "q4k_codec.hpp"

#include <cmath>
#include <cstdint>

namespace zero {
bool q4k_codec_tests() {
  BlockQ4K b{0x3c00, 0x3c00, {}, {}}; // d = dmin = 1
  const uint8_t pattern[12] = {0x45, 0x8a, 0xc3, 0x0f, 0x12, 0x23,
                               0x34, 0x3f, 0xa1, 0xb2, 0xc3, 0xd4};
  for (uint32_t i = 0; i < 12; ++i) b.scales[i] = pattern[i];
  for (uint32_t i = 0; i < 128; ++i) b.qs[i] = static_cast<uint8_t>(i ^ (i >> 1u));
  const auto decoded = decode_block(b);
  const uint8_t expected_scales[8] = {5, 10, 3, 15, 17, 34, 51, 4};
  const uint8_t expected_minima[8] = {18, 35, 52, 63, 10, 11, 12, 13};
  for (uint32_t i = 0; i < 256; ++i) {
    const auto item = decode_q4k(b, i);
    if (item.q > 15 || item.scale > 63 || item.min > 63 ||
        item.scale != expected_scales[i / 32u] || item.min != expected_minima[i / 32u] ||
        !std::isfinite(item.value) || item.value != decoded[i]) return false;
  }
  return decode_q4k(b, 256).q == decode_q4k(b, 0).q;
}

bool run_q4k_codec_tests() { return q4k_codec_tests(); }
} // namespace zero

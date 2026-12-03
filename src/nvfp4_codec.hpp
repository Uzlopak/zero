#ifndef ZERO_NVFP4_CODEC_HPP
#define ZERO_NVFP4_CODEC_HPP

#include <array>
#include <cstddef>
#include <cstdint>

namespace zero {
// GGUF NVFP4 stores four UE4M3 scales followed by four eight-byte groups.
// In each K16 group, low nibbles encode K0..7 and high nibbles K8..15.
struct BlockNVFP4 {
  uint8_t scales[4];
  uint8_t qs[32];
};

static_assert(offsetof(BlockNVFP4, scales) == 0);
static_assert(offsetof(BlockNVFP4, qs) == 4);
static_assert(sizeof(BlockNVFP4) == 36);

float nvfp4_scale(uint8_t exponent);
float nvfp4_value(const BlockNVFP4& block, uint32_t index);
std::array<float, 64> nvfp4_decode_block(const BlockNVFP4& block);
bool nvfp4_codec_tests();
}

#endif  // ZERO_NVFP4_CODEC_HPP

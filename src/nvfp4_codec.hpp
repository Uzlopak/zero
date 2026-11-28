#ifndef ZERO_NVFP4_CODEC_HPP
#define ZERO_NVFP4_CODEC_HPP

#include <array>
#include <cstddef>
#include <cstdint>

namespace zero {
// NVFP4 stores four E8M0 scale bytes followed by 32 packed FP4 bytes.
// Each scale byte applies to the next 16 weights; each payload byte stores
// the low nibble before the high nibble.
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

#pragma once
#include <array>
#include <cstdint>
namespace zero {
struct BlockQ4K { uint16_t d, dmin; uint8_t scales[12]; uint8_t qs[128]; };
static_assert(sizeof(BlockQ4K)==144);
struct Q4KDecoded { uint8_t q; uint8_t scale; uint8_t min; float value; };
Q4KDecoded decode_q4k(const BlockQ4K&, uint32_t index);
std::array<float,256> decode_block(const BlockQ4K&);
}


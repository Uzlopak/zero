// What `moe_tile_a16` computes: a byte repack of the packed operand words into the tiles of the expert lists, with
// no arithmetic. Expert e has counts[e] entries and its tiles start at tile starts[e] / 8. Tile t (8t < count) holds
// eight entries; entry j reads list position min(8t + j, count - 1) and token order[e * capacity + position] / used.
// Word offsets below are relative to the tile, which is blocks * 136 words. For operand block g (32 channels,
// blocks = k / 32) and plane p (0 or 1, 32 bytes each), the token's bytes sit at
// capacity * blocks + (token / 8 * blocks + g) * 128 + 64 p + token % 8 * 8 + c / 4, byte c % 4, for channel c.
// Channel c goes to byte b = 2 (c % 16) + c / 16 of entry j: word g * 128 + 64 p + 8 j + b / 4, byte b % 4.
// Channels 0-15 land on the even bytes and channels 16-31 on the odd ones. The scale of block g is copied as one
// word to blocks * 128 + 8 g + j, from words g * capacity + token.
#include "studio/reference.hpp"
#include <algorithm>
#include <cstring>

namespace zero {
namespace {
template <class T>
bool load_word(const std::vector<char>& bytes, size_t index, T& out) {
  if ((index + 1) * sizeof(T) > bytes.size()) return false;
  std::memcpy(&out, bytes.data() + index * sizeof(T), sizeof(T));
  return true;
}

bool store_byte(std::vector<char>& out, size_t word, unsigned byte, uint8_t value) {
  uint32_t bits;
  if (!load_word(out, word, bits)) return false;
  bits = (bits & ~(0xffu << (8 * byte))) | (uint32_t(value) << (8 * byte));
  std::memcpy(out.data() + word * 4, &bits, 4);
  return true;
}

bool store_word(std::vector<char>& out, size_t word, uint32_t value) {
  if ((word + 1) * 4 > out.size()) return false;
  std::memcpy(out.data() + word * 4, &value, 4);
  return true;
}
}

Result<std::vector<char>> studio_reference_moe_tile_a16(const StudioCase& spec, const StudioBytes& inputs) {
  const auto& args = spec.stages.front().args;
  if (args.size() != 8 || spec.outputs.size() != 1)
    return failure("studio: moe_tile_a16 takes words, counts, order, starts, tiles and k, capacity, used");
  const auto words = inputs.find(args[0]), counts = inputs.find(args[1]), order = inputs.find(args[2]),
             starts = inputs.find(args[3]);
  if (words == inputs.end() || counts == inputs.end() || order == inputs.end() || starts == inputs.end())
    return failure("studio: moe_tile_a16 needs words, counts, order and starts as inputs");
  ZERO_ASSIGN(k, parse_number<uint32_t>(args[5], "k"));
  ZERO_ASSIGN(capacity, parse_number<uint32_t>(args[6], "capacity"));
  ZERO_ASSIGN(used, parse_number<uint32_t>(args[7], "used"));
  if (k == 0 || k % 32 || used == 0 || capacity == 0)
    return failure("studio: moe_tile_a16 needs k a multiple of 32, and capacity and used above zero");
  const size_t blocks = k / 32;
  size_t size = 0;
  for (const auto& buffer : spec.buffers)
    if (buffer.name == spec.outputs[0]) size = buffer.bytes;
  std::vector<char> out(size, 0);
  const size_t experts = std::min(counts->second.size(), starts->second.size()) / 4;
  for (size_t e = 0; e < experts; ++e) {
    uint32_t count, start;
    if (!load_word(counts->second, e, count) || !load_word(starts->second, e, start))
      return failure("studio: moe_tile_a16 counts and starts");
    if (count > capacity) return failure("studio: moe_tile_a16 counts exceed capacity");
    for (uint32_t tile = 0; uint64_t(tile) * 8 < count; ++tile) {
      const size_t base = (size_t(start) / 8 + tile) * blocks * 136;
      for (uint32_t j = 0; j < 8; ++j) {
        const size_t position = size_t(e) * capacity + std::min<uint64_t>(uint64_t(tile) * 8 + j, count - 1);
        uint32_t id;
        if (!load_word(order->second, position, id)) return failure("studio: moe_tile_a16 order is shorter than its lists");
        const uint32_t token = id / used;
        if (token >= capacity) return failure("studio: moe_tile_a16 order names a token past capacity");
        for (size_t g = 0; g < blocks; ++g) {
          uint32_t scale;
          if (!load_word(words->second, g * capacity + token, scale)) return failure("studio: moe_tile_a16 words are too short");
          if (!store_word(out, base + blocks * 128 + g * 8 + j, scale)) return failure("studio: moe_tile_a16 tiles are too short");
          for (size_t plane = 0; plane < 2; ++plane) {
            const size_t source = capacity * blocks + (token / 8 * blocks + g) * 128 + 64 * plane + token % 8 * 8;
            for (uint32_t c = 0; c < 32; ++c) {
              uint32_t packed;
              if (!load_word(words->second, source + c / 4, packed)) return failure("studio: moe_tile_a16 words are too short");
              const auto value = uint8_t(packed >> (8 * (c % 4)));
              const uint32_t b = 2 * (c % 16) + c / 16;
              if (!store_byte(out, base + g * 128 + 64 * plane + j * 8 + b / 4, b % 4, value))
                return failure("studio: moe_tile_a16 tiles are too short");
            }
          }
        }
      }
    }
  }
  return out;
}
}

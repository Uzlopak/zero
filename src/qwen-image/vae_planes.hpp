#pragma once
// Host side of the VAE kernels' buffer layouts.
#include "core/status.hpp"
#include "qwen-image/vae_config.hpp"
#include <array>
#include <cstdint>
#include <span>
#include <vector>

namespace zero::qwen_image {
// Activations are blocked by 16 channels: [row][group][column][16], with one zero row above and below and zero columns at
// both sides, so that a 3x3 convolution needs no edge cases. All that one output row needs lies in three rows of memory.
// A buffer holds one shape for its lifetime.
struct Planes {
  uint32_t channels{}, height{}, width{};
  uint32_t groups() const { return (channels+15)/16; }
  // Pixels from a group to the next in the same row: whole tiles of 8 columns, which the other kernels write.
  uint32_t plane() const { return (width+7)/8*8+2; }
  uint32_t stride() const { return groups()*plane(); }  // pixels from a row to the next
  size_t values() const { return size_t(height+2)*stride()*16; }
  size_t index(uint32_t channel, uint32_t y, uint32_t x) const {
    return (size_t(y+1)*stride()+size_t(channel/16)*plane()+x+1)*16+channel%16;
  }
};
// [channel][row][column] values to the blocked layout and back. The border stays zero.
[[nodiscard]] Result<std::vector<float>> to_planes(const Planes&, std::span<const float> planar);
[[nodiscard]] Result<std::vector<float>> from_planes(const Planes&, std::span<const float> blocked);

// vae_conv's operands. weights: per tile of 16 output channels, per tap, per group of 16 inputs, two 8x8 dpas B
// tiles (outputs 0-7, then 8-15): dword i * 8 + l holds inputs 2i and 2i+1 of row l. bias: 16 a tile. Missing channels
// are zero.
struct PackedConv {
  std::vector<_Float16> weights;
  std::vector<float> bias;
};
[[nodiscard]] Result<PackedConv> pack_conv(const Conv&);
// How vae_conv splits an image. Two threads take 64 columns of one row and a pair of tiles of 16 outputs. The pairs of
// tiles are cut into `chunk`s of at most nine, which go over the whole image one after the other.
struct ConvGrid {
  static constexpr uint32_t threads=64;
  uint32_t chunk{};
  std::array<uint32_t,3> groups{};
};
[[nodiscard]] ConvGrid conv_grid(uint32_t height, uint32_t width, uint32_t output_groups);
// How vae_conv_prep splits an image: a group of threads takes `blocks` whole blocks of 64 columns of a row, with all their
// outputs in `chunk` pairs of tiles.
struct FusedGrid {
  uint32_t chunk{}, blocks{};
  std::array<uint32_t,3> groups{};
};
[[nodiscard]] FusedGrid fused_grid(uint32_t height, uint32_t width, uint32_t output_groups);
// Whether vae_conv_prep takes the shape and is faster than vae_conv and vae_prep.
[[nodiscard]] bool fuses(const Planes& in, uint32_t outputs);
}

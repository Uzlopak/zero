#pragma once
// Host side of the VAE kernels' buffer layouts.
#include "core/status.hpp"
#include "qwen-image/vae_config.hpp"
#include <cstdint>
#include <span>
#include <vector>

namespace zero::qwen_image {
// Activations are blocked by 16 channels: [group][row][column][16], with one zero row above and below and zero
// columns at both sides, so that a 3x3 convolution needs no edge cases. A buffer holds one shape for its lifetime.
struct Planes {
  uint32_t channels{}, height{}, width{};
  uint32_t groups() const { return (channels+15)/16; }
  // The convolution reads whole tiles of 32 columns.
  uint32_t stride() const { return (width+31)/32*32+2; }
  size_t plane() const { return size_t(height+2)*stride(); }  // pixels of one group
  size_t values() const { return size_t(groups())*plane()*16; }
  size_t index(uint32_t channel, uint32_t y, uint32_t x) const {
    return (size_t(channel/16)*plane()+size_t(y+1)*stride()+x+1)*16+channel%16;
  }
};
// [channel][row][column] values to the blocked layout and back. The border stays zero.
[[nodiscard]] Result<std::vector<float>> to_planes(const Planes&, std::span<const float> planar);
[[nodiscard]] Result<std::vector<float>> from_planes(const Planes&, std::span<const float> blocked);

// vae_conv's operands. weights: per tile of 16 output channels, per tap, per group of 16 inputs, two 8x8 dpas B
// tiles (even, then odd output channels): dword i * 8 + l holds inputs 2i and 2i+1 of row l. bias: per tile,
// even then odd channels. Missing channels are zero.
struct PackedConv {
  std::vector<_Float16> weights;
  std::vector<float> bias;
};
[[nodiscard]] Result<PackedConv> pack_conv(const Conv&);
}

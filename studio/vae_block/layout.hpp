#pragma once
// Host side of the new VAE layouts, for the check program.
#include "qwen-image/vae_planes.hpp"

namespace zero::studio {
// The archived vae_conv's order: [group][row + 1][column + 1][16], rows of whole tiles of 32 columns; its weights: even, then odd outputs.
struct OldPlanes {
  uint32_t channels{}, height{}, width{};
  uint32_t groups() const { return (channels+15)/16; }
  uint32_t stride() const { return (width+31)/32*32+2; }
  size_t plane() const { return size_t(height+2)*stride(); }
  size_t values() const { return size_t(groups())*plane()*16; }
  size_t index(uint32_t c, uint32_t y, uint32_t x) const { return (size_t(c/16)*plane()+size_t(y+1)*stride()+x+1)*16+c%16; }
};
inline qwen_image::PackedConv old_conv(const qwen_image::Conv& c) {
  const size_t taps=size_t(c.kernel)*c.kernel, tiles=(c.outputs+15)/16, groups=c.inputs/16; size_t at=0;
  qwen_image::PackedConv out{std::vector<_Float16>(tiles*taps*groups*256),std::vector<float>(tiles*16,0.0f)};
  for (size_t tile=0;tile<tiles;++tile) for (size_t tap=0;tap<taps;++tap) for (size_t g=0;g<groups;++g) for (size_t odd=0;odd<2;++odd)
    for (size_t i=0;i<8;++i) for (size_t lane=0;lane<8;++lane) for (size_t k=0;k<2;++k,++at) {
      const size_t o=tile*16+2*lane+odd; if (o<c.outputs) out.weights[at]=static_cast<_Float16>(c.weight[(o*c.inputs+g*16+2*i+k)*taps+tap]);
    }
  for (size_t o=0;o<c.outputs;++o) out.bias[o/16*16+o%2*8+o%16/2]=c.bias[o];
  return out;
}
// [row + 1][group of 16][column + 1][16]: what a convolution step reads lies in one row, 32 bytes a pixel, instead of a plane apart.
struct Rows {
  uint32_t channels{}, height{}, width{};
  uint32_t groups() const { return (channels+15)/16; }
  uint32_t stride() const { return width+2; }
  size_t values() const { return size_t(height+2)*groups()*stride()*16; }
  size_t index(uint32_t c, uint32_t y, uint32_t x) const { return ((size_t(y+1)*groups()+c/16)*stride()+x+1)*16+c%16; }
};
// Per tile of 16 outputs, tap and group of 16 inputs two operands of 8 x 8 dwords, outputs 0-7 and 8-15.
inline std::vector<_Float16> conv_weights(const qwen_image::Conv& c) {
  const size_t taps=size_t(c.kernel)*c.kernel, tiles=(c.outputs+15)/16, groups=c.inputs/16; std::vector<_Float16> out(tiles*taps*groups*256); size_t at=0;
  for (size_t tile=0;tile<tiles;++tile) for (size_t tap=0;tap<taps;++tap) for (size_t g=0;g<groups;++g) for (size_t half=0;half<2;++half)
    for (size_t i=0;i<8;++i) for (size_t lane=0;lane<8;++lane) for (size_t k=0;k<2;++k,++at) {
      const size_t o=tile*16+half*8+lane; if (o<c.outputs) out[at]=static_cast<_Float16>(c.weight[(o*c.inputs+g*16+2*i+k)*taps+tap]);
    }
  return out;
}
}

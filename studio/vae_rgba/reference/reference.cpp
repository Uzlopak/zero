// What `vae_rgba` computes: (v + 1) / 2 clamped to [0, 1], times 255 plus a half (one fused step), truncated, for
// the four channels of each pixel.
#include "studio/image_reference.hpp"
#include <algorithm>
#include <cmath>

namespace zero {
Result<std::vector<char>> studio_reference_vae_rgba(const StudioCase& spec, const StudioBytes& inputs) {
  const ImageReference r(spec,inputs);
  ZERO_ASSIGN(width,r.u32(2));
  ZERO_ASSIGN(stride,r.u32(3));
  const size_t height=spec.stages.front().launch.grid[1];
  ZERO_ASSIGN(x,r.input<float>(0,(height+2)*stride*16));
  ZERO_ASSIGN(pixels,r.output<uint8_t>(1,height*width*4));
  for (size_t row=0;row<height;++row)
    for (size_t column=0;column<width;++column)
      for (size_t c=0;c<4;++c) {
        const float v=x[((row+1)*stride+column+1)*16+c];
        const float unit=std::clamp((v+1.0f)*0.5f,0.0f,1.0f);
        pixels[(row*width+column)*4+c]=static_cast<uint8_t>(std::fma(unit,255.0f,0.5f));
      }
  return studio_bytes(pixels);
}
}

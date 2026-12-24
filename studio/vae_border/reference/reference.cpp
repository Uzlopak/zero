// What `vae_border` computes: zeroes the rows above and below the image and the columns beside it, of every
// group of a blocked FP16 tensor. Everything else keeps its value.
#include "studio/image_reference.hpp"
#include <algorithm>

namespace zero {
Result<std::vector<char>> studio_reference_vae_border(const StudioCase& spec, const StudioBytes& inputs) {
  const ImageReference r(spec,inputs);
  ZERO_ASSIGN(width,r.u32(1));
  ZERO_ASSIGN(height,r.u32(2));
  ZERO_ASSIGN(stride,r.u32(3));
  ZERO_ASSIGN(plane,r.u32(4));
  const size_t groups=spec.stages.front().launch.grid[1];
  if (stride<width+2 || plane<size_t(height+2)*stride) return failure("studio: vae_border shape");
  ZERO_ASSIGN(y,r.output<uint16_t>(0,groups*plane*16));
  const auto clear=[&](size_t pixel) { std::fill_n(y.begin()+std::ptrdiff_t(pixel*16),16,uint16_t(0)); };
  for (size_t g=0;g<groups;++g) {
    const size_t base=g*plane;
    for (size_t i=0;i<size_t(width)+2;++i) { clear(base+i); clear(base+size_t(height+1)*stride+i); }
    for (size_t i=0;i<height;++i) { clear(base+(i+1)*stride); clear(base+(i+1)*stride+width+1); }
  }
  return studio_bytes(y);
}
}

// What `vae_latent` computes: the planar latent times the channel's deviation plus its mean (one fused step),
// rounded to FP16 in the blocked layout.
#include "studio/image_reference.hpp"
#include <cmath>

namespace zero {
Result<std::vector<char>> studio_reference_vae_latent(const StudioCase& spec, const StudioBytes& inputs) {
  const ImageReference r(spec,inputs);
  ZERO_ASSIGN(width,r.u32(4));
  ZERO_ASSIGN(height,r.u32(5));
  ZERO_ASSIGN(stride,r.u32(6));
  ZERO_ASSIGN(plane,r.u32(7));
  const size_t channels=spec.stages.front().launch.grid[2];
  if (channels%16 || stride<width+2 || plane<size_t(height+2)*stride) return failure("studio: vae_latent shape");
  ZERO_ASSIGN(x,r.input<float>(0,channels*height*width));
  ZERO_ASSIGN(mean,r.input<float>(1,channels));
  ZERO_ASSIGN(deviation,r.input<float>(2,channels));
  ZERO_ASSIGN(y,r.output<std::float16_t>(3,channels*plane));
  for (size_t c=0;c<channels;++c)
    for (size_t row=0;row<height;++row)
      for (size_t column=0;column<width;++column)
        y[(c/16*plane+(row+1)*stride+column+1)*16+c%16]=
            static_cast<std::float16_t>(std::fma(x[(c*height+row)*width+column],deviation[c],mean[c]));
  return studio_bytes(y);
}
}

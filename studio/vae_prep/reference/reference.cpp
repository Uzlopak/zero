// What `vae_prep` computes in its exact modes: the blocked FP16 copy of an FP32 tensor (mode 0), or of the
// nearest pixel of one half the size (mode 3). The norm modes use the GPU's approximate math.
#include "studio/image_reference.hpp"

namespace zero {
Result<std::vector<char>> studio_reference_vae_prep(const StudioCase& spec, const StudioBytes& inputs) {
  const ImageReference r(spec,inputs);
  ZERO_ASSIGN(width,r.u32(3));
  ZERO_ASSIGN(stride_in,r.u32(4));
  ZERO_ASSIGN(plane_in,r.u32(5));
  ZERO_ASSIGN(stride_out,r.u32(6));
  ZERO_ASSIGN(plane_out,r.u32(7));
  ZERO_ASSIGN(groups,r.u32(8));
  ZERO_ASSIGN(mode,r.u32(9));
  if (mode!=0 && mode!=3) return failure("studio: the vae_prep reference covers modes 0 and 3");
  const size_t height=spec.stages.front().launch.grid[1], shift=mode==3;
  ZERO_ASSIGN(x,r.input<float>(0,size_t(groups)*plane_in*16));
  ZERO_ASSIGN(y,r.output<std::float16_t>(2,size_t(groups)*plane_out*16));
  for (size_t g=0;g<groups;++g)
    for (size_t row=0;row<height;++row)
      for (size_t column=0;column<width;++column)
        for (size_t c=0;c<16;++c)
          y[(g*plane_out+(row+1)*stride_out+column+1)*16+c]=static_cast<std::float16_t>(
              x[(g*plane_in+((row>>shift)+1)*stride_in+(column>>shift)+1)*16+c]);
  return studio_bytes(y);
}
}

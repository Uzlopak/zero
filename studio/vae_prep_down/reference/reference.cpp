// What `vae_prep_down` computes: the FP16 copy of a blocked FP32 tensor of 2 width by height pixels, the even columns of a
// group's row from 0 (width values, then zeros up to `odd`), the odd ones from `odd` in whole eights. Rows 0 and
// height + 1 are zero.
#include "studio/image_reference.hpp"

namespace zero {
Result<std::vector<char>> studio_reference_vae_prep_down(const StudioCase& spec, const StudioBytes& inputs) {
  const ImageReference r(spec,inputs);
  ZERO_ASSIGN(width,r.u32(2));
  ZERO_ASSIGN(height,r.u32(3));
  ZERO_ASSIGN(groups,r.u32(4));
  ZERO_ASSIGN(plane_in,r.u32(5));
  ZERO_ASSIGN(odd,r.u32(6));
  ZERO_ASSIGN(stride,r.u32(7));
  const size_t odds=(width+7)/8*8;
  if (odd<=width || odd%8 || stride<odd+odds) return failure("studio: vae_prep_down layout");
  ZERO_ASSIGN(x,r.input<float>(0,(height+1)*size_t(groups)*plane_in*16));
  ZERO_ASSIGN(y,r.output<std::float16_t>(1,(height+2)*size_t(groups)*stride*16));
  for (size_t row=0;row<size_t(height)+2;++row)
    for (size_t g=0;g<groups;++g)
      for (size_t pixel=0;pixel<odd+odds;++pixel) {
        const bool second=pixel>=odd;
        const size_t column=second?pixel-odd:pixel;
        const bool inside=row>0 && row<=height && column<width;
        for (size_t c=0;c<16;++c)
          y[((row*groups+g)*stride+pixel)*16+c]=inside
              ?static_cast<std::float16_t>(x[((row*groups+g)*plane_in+2*column+second+1)*16+c]):std::float16_t(0.0f);
      }
  return studio_bytes(y);
}
}

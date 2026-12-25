// What `vae_conv` computes: y = conv(x) + bias (+ y when add), x FP16 and y FP32, both blocked by 16 channels
// with a zero border (vae_planes.hpp). Weights in pack_conv's order.
#include "studio/image_reference.hpp"
#include <bit>

namespace zero {
Result<std::vector<char>> studio_reference_vae_conv(const StudioCase& spec, const StudioBytes& inputs) {
  const ImageReference r(spec,inputs);
  ZERO_ASSIGN(width,r.u32(4));
  ZERO_ASSIGN(stride,r.u32(5));
  ZERO_ASSIGN(plane,r.u32(6));
  ZERO_ASSIGN(groups,r.u32(7));
  ZERO_ASSIGN(size,r.u32(8));
  ZERO_ASSIGN(add,r.u32(9));
  const auto& grid=spec.stages.front().launch.grid;
  const size_t height=grid[1], tiles=grid[2], margin=size==3?0:1;
  if ((size!=1 && size!=3) || stride<width+2 || plane<(height+2)*stride) return failure("studio: vae_conv shape");
  ZERO_ASSIGN(x,r.input<uint16_t>(0,size_t(groups)*plane*16));
  ZERO_ASSIGN(w,r.input<uint16_t>(1,tiles*size*size*groups*256));
  ZERO_ASSIGN(bias,r.input<float>(2,tiles*16));
  ZERO_ASSIGN(y,r.output<float>(3,tiles*plane*16));
  const auto half=[](uint16_t bits) { return float(std::bit_cast<std::float16_t>(bits)); };
  for (size_t o=0;o<tiles*16;++o)
    for (size_t row=0;row<height;++row)
      for (size_t column=0;column<width;++column) {
        const size_t tile=o/16, lane=o%16/2, odd=o%2;
        float sum=0;
        for (size_t tap=0;tap<size_t(size)*size;++tap) {
          const size_t pixel=(row+margin+tap/size)*stride+column+margin+tap%size;
          for (size_t g=0;g<groups;++g) {
            const size_t base=(tile*size*size*groups+tap*groups+g)*128+odd*64;
            for (size_t c=0;c<16;++c)
              sum+=half(x[(g*plane+pixel)*16+c])*half(w[(base+c/2*8+lane)*2+c%2]);
          }
        }
        float& to=y[(tile*plane+(row+1)*stride+column+1)*16+o%16];
        const float value=sum+bias[tile*16+odd*8+lane];
        to=add?to+value:value;
      }
  return studio_bytes(y);
}
}

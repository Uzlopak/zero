// What `vae_down` computes, pixel by pixel of the whole tiles of 8 columns it writes (x and y blocked FP32 with a border
// of one). step 0: the mean of each 2x2 square of x, the two columns of a row added first; with temporal 2, output channel
// 2c + 1 holds the mean of channel c and the even channels are zero. step 1: y plus x at the odd rows and columns.
#include "studio/image_reference.hpp"
#include <bit>

namespace zero {
Result<std::vector<char>> studio_reference_vae_down(const StudioCase& spec, const StudioBytes& inputs) {
  const ImageReference r(spec,inputs);
  ZERO_ASSIGN(stride_in,r.u32(2));
  ZERO_ASSIGN(plane_in,r.u32(3));
  ZERO_ASSIGN(stride_out,r.u32(4));
  ZERO_ASSIGN(plane_out,r.u32(5));
  ZERO_ASSIGN(temporal,r.u32(6));
  ZERO_ASSIGN(step,r.u32(7));
  const auto& grid=spec.stages.front().launch.grid;
  const size_t tiles=grid[0], height=grid[1], groups=grid[2];
  if ((temporal!=1 && temporal!=2) || step>1 || (step==1 && temporal!=1)) return failure("studio: vae_down step");
  const size_t groups_in=temporal==2?(groups+1)/2:groups;
  ZERO_ASSIGN(x,r.input<float>(0,height*2*size_t(stride_in)*16+((groups_in-1)*size_t(plane_in)+tiles*16+1)*16));
  ZERO_ASSIGN(y,r.output<float>(1,(height+2)*size_t(stride_out)*16));
  for (size_t g=0;g<groups;++g)
    for (size_t row=0;row<height;++row)
      for (size_t column=0;column<tiles*8;++column) {
        const size_t first=(2*row+1)*stride_in+(g/temporal)*plane_in+2*column+1, second=first+stride_in;
        float* to=&y[((row+1)*stride_out+g*plane_out+column+1)*16];
        for (size_t c=0;c<16;++c) {
          if (step==1) { to[c]+=x[(second+1)*16+c]; continue; }
          if (temporal==2 && c%2==0) { to[c]=0.0f; continue; }
          const size_t from=temporal==2?(g%2)*8+c/2:c;
          const float upper=x[first*16+from]+x[(first+1)*16+from];
          const float lower=x[second*16+from]+x[(second+1)*16+from];
          to[c]=(upper+lower)*0.25f;
        }
      }
  return studio_bytes(y);
}
}

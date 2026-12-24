// What `vae_dup` computes: output channel o of pixel (x, y) is input channel
// (((o * t + t - 1) * 2 + y % 2) * 2 + x % 2) / repeats of pixel (x / 2, y / 2), both blocked FP32.
#include "studio/image_reference.hpp"

namespace zero {
Result<std::vector<char>> studio_reference_vae_dup(const StudioCase& spec, const StudioBytes& inputs) {
  const ImageReference r(spec,inputs);
  ZERO_ASSIGN(stride_in,r.u32(2));
  ZERO_ASSIGN(plane_in,r.u32(3));
  ZERO_ASSIGN(stride_out,r.u32(4));
  ZERO_ASSIGN(plane_out,r.u32(5));
  ZERO_ASSIGN(temporal,r.u32(6));
  ZERO_ASSIGN(repeats,r.u32(7));
  const auto& grid=spec.stages.front().launch.grid;
  const size_t width=grid[0], height=grid[1], channels=size_t(grid[2])*16;
  if (!temporal || !repeats) return failure("studio: vae_dup factors");
  const size_t inputs_used=channels*temporal*4/repeats;
  ZERO_ASSIGN(x,r.input<uint32_t>(0,(inputs_used+15)/16*plane_in*16));
  ZERO_ASSIGN(y,r.output<uint32_t>(1,size_t(grid[2])*plane_out*16));
  for (size_t o=0;o<channels;++o)
    for (size_t row=0;row<height;++row)
      for (size_t column=0;column<width;++column) {
        const size_t k=(((o*temporal+temporal-1)*2+row%2)*2+column%2)/repeats;
        const size_t from=(row/2+1)*stride_in+column/2+1;
        y[(o/16*plane_out+(row+1)*stride_out+column+1)*16+o%16]=x[(k/16*plane_in+from)*16+k%16];
      }
  return studio_bytes(y);
}
}

// What `vl_patch_input` computes: the RGB image (interleaved bytes, 32*grid_width pixels across) is cut into 32x32 tiles
// in raster order, and each tile into four 16x16 patches in the order top-left, top-right, bottom-left, bottom-right.
// Each patch becomes one row of 768 FP16 values: the R plane (256 values, row-major), then G, then B. A value is
// (c / 255 - 0.5) / 0.5, with the division by 255 done as a multiply by its float reciprocal, as the kernel does.
// Elements are the tiles, grid_width * grid_height. Bytes past the written rows stay zero.
#include "studio/reference.hpp"
#include <cstring>
#include <stdfloat>

namespace zero {
Result<std::vector<char>> studio_reference_vl_patch_input(const StudioCase& spec, const StudioBytes& inputs) {
  const auto& args=spec.stages.front().args;
  if (args.size()!=3 || spec.outputs.size()!=1) return failure("studio: vl_patch_input takes rgb, packed, grid_width and outputs packed");
  const auto rgb=inputs.find(args[0]);
  ZERO_ASSIGN(width,parse_number<uint32_t>(args[2],"grid_width"));
  size_t size=0;
  for (const auto& buffer:spec.buffers) if (buffer.name==spec.outputs[0]) size=buffer.bytes;
  if (width==0 || spec.elements==0 || spec.elements%width!=0 || rgb==inputs.end())
    return failure("studio: vl_patch_input needs rgb as an input and elements = grid_width * grid_height");
  const size_t tiles_x=width, tiles_y=spec.elements/width;
  const size_t pixels_x=32*tiles_x;
  const size_t patches=spec.elements*4;
  if (rgb->second.size()<pixels_x*32*tiles_y*3 || size<patches*768*2)
    return failure("studio: vl_patch_input: rgb or packed is too small for elements tiles");
  std::vector<char> out(size,0);
  const float reciprocal=1.0f/255.0f;
  for (size_t ty=0;ty<tiles_y;++ty)
    for (size_t tx=0;tx<tiles_x;++tx)
      for (size_t quad=0;quad<4;++quad) {
        const size_t row=(ty*tiles_x+tx)*4+quad;
        const size_t x0=tx*32+(quad&1)*16, y0=ty*32+(quad>>1)*16;
        for (size_t py=0;py<16;++py)
          for (size_t px=0;px<16;++px) {
            const size_t at=((y0+py)*pixels_x+x0+px)*3;
            const size_t plane=py*16+px;
            for (size_t c=0;c<3;++c) {
              const float scaled=float(uint8_t(rgb->second[at+c]))*reciprocal;
              const float normalized=(scaled-0.5f)*2.0f;
              const std::float16_t h=static_cast<std::float16_t>(normalized);
              uint16_t bits;
              std::memcpy(&bits,&h,2);
              const size_t index=row*768+c*256+plane;
              std::memcpy(out.data()+index*2,&bits,2);
            }
          }
      }
  return out;
}
}  // namespace zero

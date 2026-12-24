// What `text_embed` computes: the tokens' rows of a Q8_0 table (an FP16 scale and 32 bytes per 32 values).
#include "studio/image_reference.hpp"

namespace zero {
Result<std::vector<char>> studio_reference_text_embed(const StudioCase& spec, const StudioBytes& inputs) {
  const ImageReference r(spec,inputs);
  ZERO_ASSIGN(width,r.u32(3));
  const auto& launch=spec.stages.front().launch;
  const size_t tokens=launch.grid[0], blocks=width/32;
  ZERO_ASSIGN(ids,r.input<uint32_t>(0,tokens));
  ZERO_ASSIGN(table,r.input<uint8_t>(1,blocks*34));
  ZERO_ASSIGN(y,r.output<float>(2,tokens*width));
  for (size_t t=0;t<tokens;++t)
    for (size_t b=0;b<blocks;++b) {
      const size_t at=(size_t(ids[t])*blocks+b)*34;
      if (at+34>table.size()) return failure("studio: text_embed token outside the table");
      std::float16_t scale;
      std::memcpy(&scale,table.data()+at,2);
      for (size_t i=0;i<32;++i) y[t*width+b*32+i]=float(static_cast<int8_t>(table[at+2+i]))*float(scale);
    }
  return studio_bytes(y);
}
}

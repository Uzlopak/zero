// What `vae_attn_pack` computes: FP16 copies of the blocked q, k and v channels in the matrix engine's layouts
// (the kernel's header), a token being a pixel of the grid padded to tokens_wide columns.
#include "studio/image_reference.hpp"

namespace zero {
Result<std::vector<char>> studio_reference_vae_attn_pack(const StudioCase& spec, const StudioBytes& inputs) {
  const ImageReference r(spec,inputs);
  ZERO_ASSIGN(wide,r.u32(4));
  ZERO_ASSIGN(stride,r.u32(5));
  ZERO_ASSIGN(plane,r.u32(6));
  ZERO_ASSIGN(groups,r.u32(7));
  const size_t tiles=spec.stages.front().launch.grid[0], key_groups=(tiles+1)/2;
  if (!wide || wide%8) return failure("studio: vae_attn_pack takes rows in eights");
  ZERO_ASSIGN(x,r.input<float>(0,size_t(3)*groups*plane*16));
  ZERO_ASSIGN(q,r.output<std::float16_t>(1,tiles*groups*128));
  ZERO_ASSIGN(k,r.output<std::float16_t>(2,tiles*groups*128));
  ZERO_ASSIGN(v,r.output<std::float16_t>(3,key_groups*groups*256));
  for (size_t token=0;token<tiles*8;++token)
    for (size_t g=0;g<groups;++g)
      for (size_t c=0;c<16;++c) {
        const size_t pixel=(token/wide+1)*stride+token%wide+1, index=(token/8)*groups+g, lane=token%8;
        const auto channel=[&](size_t which) {
          const size_t at=((which*groups+g)*plane+pixel)*16+c;
          return at<x.size()?static_cast<std::float16_t>(x[at]):std::float16_t(0);
        };
        q[(index*8+lane)*16+c]=channel(0);
        k[(index*64+c/2*8+lane)*2+c%2]=channel(1);
        const size_t key=token%16, half=(key/2*8+c/2)*2+key%2;
        v[((token/16)*groups+g)*256+(c%2)*128+half]=channel(2);
      }
  std::vector<char> out;
  studio_append(out,q);
  studio_append(out,k);
  studio_append(out,v);
  return out;
}
}

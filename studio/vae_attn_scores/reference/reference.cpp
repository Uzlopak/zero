// What `vae_attn_scores` computes: scores[query][key] = scale * q . k over the groups of 16 FP16 channels, from
// vae_attn_pack's layouts.
#include "studio/image_reference.hpp"
#include <bit>

namespace zero {
Result<std::vector<char>> studio_reference_vae_attn_scores(const StudioCase& spec, const StudioBytes& inputs) {
  const ImageReference r(spec,inputs);
  ZERO_ASSIGN(tiles,r.u32(3));
  ZERO_ASSIGN(groups,r.u32(4));
  const auto& args=spec.stages.front().args;
  if (args.size()!=6) return failure("studio: vae_attn_scores takes six arguments");
  ZERO_ASSIGN(scale,parse_number<float>(args[5],"scale"));
  ZERO_ASSIGN(q,r.input<uint16_t>(0,size_t(tiles)*groups*128));
  ZERO_ASSIGN(k,r.input<uint16_t>(1,size_t(tiles)*groups*128));
  const size_t tokens=size_t(tiles)*8;
  ZERO_ASSIGN(scores,r.output<float>(2,tokens*tokens));
  const auto half=[](uint16_t bits) { return float(std::bit_cast<std::float16_t>(bits)); };
  for (size_t query=0;query<tokens;++query)
    for (size_t key=0;key<tokens;++key) {
      float sum=0;
      for (size_t g=0;g<groups;++g)
        for (size_t c=0;c<16;++c)
          sum+=half(q[((query/8)*groups+g)*128+(query%8)*16+c])*
               half(k[(((key/8)*groups+g)*64+c/2*8+key%8)*2+c%2]);
      scores[query*tokens+key]=sum*scale;
    }
  return studio_bytes(scores);
}
}

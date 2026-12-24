// What `dit_attn` computes: softmax(q k / sqrt(128)) v per head of 128 over the prefix keys then the image keys,
// a causal query seeing only keys up to its own index. Layouts as dit_qkv writes them.
#include "studio/image_reference.hpp"
#include <algorithm>
#include <bit>
#include <cmath>

namespace zero {
Result<std::vector<char>> studio_reference_dit_attn(const StudioCase& spec, const StudioBytes& inputs) {
  const ImageReference r(spec,inputs);
  ZERO_ASSIGN(width,r.u32(6));
  ZERO_ASSIGN(queries,r.u32(7));
  ZERO_ASSIGN(query_tiles,r.u32(8));
  ZERO_ASSIGN(prefix_count,r.u32(9));
  ZERO_ASSIGN(prefix_tiles,r.u32(10));
  ZERO_ASSIGN(image_count,r.u32(11));
  ZERO_ASSIGN(image_tiles,r.u32(12));
  ZERO_ASSIGN(causal,r.u32(13));
  ZERO_ASSIGN(group,r.u32(14));
  const size_t heads=width/128;
  if (!heads || !group || heads%group || queries>size_t(query_tiles)*8) return failure("studio: dit_attn shape");
  if (prefix_count>size_t(prefix_tiles)*8 || image_count>size_t(image_tiles)*8) return failure("studio: dit_attn keys");
  const size_t key_heads=heads/group;
  ZERO_ASSIGN(q,r.input<uint16_t>(0,heads*query_tiles*8*128));
  std::vector<uint16_t> keys[2], values[2];
  const size_t counts[2]={prefix_count,image_count}, tiles[2]={prefix_tiles,image_tiles};
  for (size_t s=0;s<2;++s) {
    ZERO_ASSIGN(k,r.input<uint16_t>(1+2*s,key_heads*tiles[s]*8*128));
    ZERO_ASSIGN(v,r.input<uint16_t>(2+2*s,key_heads*(tiles[s]/2)*16*128));
    keys[s]=std::move(k);
    values[s]=std::move(v);
  }
  const auto half=[](uint16_t bits) { return float(std::bit_cast<std::float16_t>(bits)); };
  ZERO_ASSIGN(out,r.output<float>(5,size_t(queries)*width));
  for (size_t head=0;head<heads;++head)
    for (size_t query=0;query<queries;++query) {
      const size_t key_head=head/group;
      float a[128];
      for (size_t d=0;d<128;++d) {
        const size_t base=((head*query_tiles+query/8)*8+d/16)*64;
        a[d]=half(q[(base+(d%16)/2*8+query%8)*2+d%2]);
      }
      std::vector<float> scores;
      std::vector<std::pair<size_t,size_t>> seen;  // source, key
      for (size_t s=0;s<2;++s)
        for (size_t key=0;key<counts[s] && !(causal && key>query);++key) {
          const size_t at=(key_head*tiles[s]+key/8)*8;
          float dot=0;
          for (size_t d=0;d<128;++d) dot+=a[d]*half(keys[s][(at+d/16)*128+(key%8)*16+d%16]);
          scores.push_back(dot*0.08838834764831845f);
          seen.push_back({s,key});
        }
      if (scores.empty()) return failure("studio: dit_attn has a query without keys");
      const float peak=*std::ranges::max_element(scores);
      float total=0;
      for (float& score:scores) { score=std::exp(score-peak); total+=score; }
      for (size_t c=0;c<128;++c) {
        float sum=0;
        for (size_t i=0;i<scores.size();++i) {
          const auto [s,key]=seen[i];
          const size_t at=(key_head*(tiles[s]/2)+key/16)*16+c/8;
          sum+=scores[i]*half(values[s][at*128+(c%8)*16+key%16]);
        }
        out[query*width+head*128+c]=sum/total;
      }
    }
  return studio_bytes(out);
}
}

// What `screen_pack` computes, for each 32-value block b of x (args[2] = blocks): words[b] is the FP32 bits of
// peak / 127, peak = max |x| over the block; words[blocks + 8 b + i] (i < 8) packs four int8 codes, byte r being
// round(clamp(x * (127 / peak), -127, 127)) of element 4 * ((i & 4) + r) + (i & 3). An all-zero block gives zeros.
#include "studio/reference.hpp"
#include <cmath>
#include <cstring>

namespace zero {
Result<std::vector<char>> studio_reference_screen_pack(const StudioCase& spec, const StudioBytes& inputs) {
  const auto& args=spec.stages.front().args;
  if (args.size()!=3 || spec.outputs.size()!=1) return failure("studio: screen_pack takes x, words, blocks and outputs words");
  const auto x=inputs.find(args[0]);
  ZERO_ASSIGN(blocks,parse_number<uint32_t>(args[2],"blocks"));
  size_t size=0;
  for (const auto& buffer:spec.buffers) if (buffer.name==spec.outputs[0]) size=buffer.bytes;
  const size_t live_words=size_t(blocks)*9;
  if (x==inputs.end() || blocks==0 || spec.elements!=blocks || live_words*4>size || size_t(blocks)*128>x->second.size())
    return failure("studio: screen_pack needs elements = blocks, x of 128 bytes a block, and words for 9 words a block");
  std::vector<char> out(size,0);
  for (size_t b=0;b<blocks;++b) {
    float v[32];
    float peak=0.f;
    for (size_t j=0;j<32;++j) {
      std::memcpy(&v[j],x->second.data()+(b*32+j)*4,4);
      peak=std::fmax(peak,std::fabs(v[j]));
    }
    const float scale=peak*(1.f/127.f);
    std::memcpy(out.data()+b*4,&scale,4);
    const float inverse=peak>0.f?127.f*(1.f/peak):0.f;
    for (size_t i=0;i<8;++i) {
      const size_t h=i&4, c=i&3;
      uint32_t word=0;
      for (size_t r=0;r<4;++r) {
        const float q=std::nearbyint(std::fmin(std::fmax(v[(h+r)*4+c]*inverse,-127.f),127.f));
        word|=uint32_t(uint8_t(int8_t(q)))<<(8*r);
      }
      std::memcpy(out.data()+(blocks+b*8+i)*4,&word,4);
    }
  }
  return out;
}
}

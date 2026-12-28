#include "studio/fill.hpp"
#include <bit>
#include <iterator>
#include <stdfloat>

namespace zero {
namespace {
// No NaN, infinity or denormal inputs: their bits are not defined alike on both sides.
constexpr float kEdges[]={0.f,-0.f,1.f,-1.f,3e38f,-3e38f,1e-20f,16777216.f};
}

void studio_fill(const StudioBuffer& b, uint32_t* out, size_t words, std::mt19937& rng, size_t first) {
  std::uniform_real_distribution<float> value(-4.f,4.f), magnitude(0.0625f,4.f);
  const auto half=[&] {
    const float x=(rng()&1?-1.f:1.f)*magnitude(rng)*(b.low?0x1p-10f:1.f);
    if (b.bf16) return std::bit_cast<uint32_t>(x)>>16;
    return uint32_t(std::bit_cast<uint16_t>(static_cast<std::float16_t>(x)));
  };
  for (size_t i=0;i<words;++i) {
    if (b.iq4xs) {
      // A unit is 1088 words: four 16-word headers, each starting with eight FP16 block scales (2^-8 here).
      const size_t at=(first+i)%1088;
      const uint32_t random=uint32_t(rng());
      out[i]=at<64 && at%16<4 ? 0x1c001c00u : random;
    }
    else if (b.nvfp4) {
      // A row is 32 words of codes and four of scales, whose bytes are 0-126 (127 is NaN, 128 up do not occur).
      const uint32_t random=uint32_t(rng());
      out[i]=(first+i)%36<32 ? random&(b.positive?0x77777777u:~0u)
                             : (random&255)%127|(random>>8&255)%127<<8|(random>>16&255)%127<<16|(random>>24)%127<<24;
    }
    else if (b.bits) out[i]=uint32_t(rng());
    else if (b.bf16 || b.fp16) { const uint32_t low=half(); out[i]=low|half()<<16; }
    else out[i]=std::bit_cast<uint32_t>(b.edges && rng()%7==0 ? kEdges[rng()%std::size(kEdges)] : value(rng)*(b.small?0x1p-16f:1.f));
  }
}
}

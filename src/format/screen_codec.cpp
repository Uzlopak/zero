#include "format/screen_codec.hpp"
#include "format/fp16.hpp"

#include <algorithm>
#include <bit>
#include <cmath>
#include <limits>

namespace zero {
Result<ScreenBlock> screen_fit(std::span<const float,32> weights) {
  float peak=0.f;
  for (const float w:weights) {
    if (!std::isfinite(w)) return failure("screen: a weight is not finite",ErrorCode::validation);
    peak=std::max(peak,std::fabs(w));
  }
  ScreenBlock best;
  float least=std::numeric_limits<float>::infinity();
  for (int t=0;t<6;++t) {
    const auto half=static_cast<std::float16_t>(std::min(peak/1.5f*(1.f-0.1f*float(t)),65504.f));
    const float step=float(half);
    if (!(step>0.f)) continue;
    ScreenBlock block;
    block.step=std::bit_cast<uint16_t>(half);
    float error=0.f;
    for (uint32_t i=0;i<32;++i) {
      // Clamped as a float: a saturated step leaves ratios no int holds.
      const int code=int(std::clamp(std::floor(weights[i]/step+2.f),0.f,3.f));
      const float difference=(float(code)-1.5f)*step-weights[i];
      error+=difference*difference;
      block.codes[i/16]|=uint32_t(code)<<((i%4)*8+(i%16/4)*2);
    }
    // The first candidate stands even with an infinite error: weights that large saturate every step alike.
    if (!best.step || error<least) { least=error; best=block; }
  }
  return best;
}

float screen_step(const ScreenBlock& block) { return fp16_value(block.step); }

int screen_level(const ScreenBlock& block, uint32_t weight) {
  weight&=31u;
  const uint32_t code=(block.codes[weight/16]>>((weight%4)*8+(weight%16/4)*2))&3u;
  return int(code)*2-3;
}
}

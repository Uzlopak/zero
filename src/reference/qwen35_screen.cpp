#include "reference/qwen35_screen.hpp"
#include "format/q8_codec.hpp"

#include <algorithm>
#include <bit>
#include <cmath>
#include <limits>
#include <stdfloat>
#include <vector>

namespace zero {
ScreenBlock qwen35_screen_fit(std::span<const float,32> weights) {
  float peak=0.f;
  for (const float w:weights) peak=std::max(peak,std::fabs(w));
  ScreenBlock best;
  float least=std::numeric_limits<float>::infinity();
  for (int t=0;t<6;++t) {
    const auto half=static_cast<std::float16_t>(peak/1.5f*(1.f-0.1f*float(t)));
    const float step=float(half);
    if (!(step>0.f)) continue;
    ScreenBlock block;
    block.step=std::bit_cast<uint16_t>(half);
    float error=0.f;
    for (uint32_t i=0;i<32;++i) {
      const int code=std::clamp(int(std::floor(weights[i]/step+2.f)),0,3);
      const float difference=(float(code)-1.5f)*step-weights[i];
      error+=difference*difference;
      block.codes[i/16]|=uint32_t(code)<<((i%4)*8+(i%16/4)*2);
    }
    if (error<least) { least=error; best=block; }
  }
  return best;
}

float qwen35_screen_step(const ScreenBlock& block) { return float(std::bit_cast<std::float16_t>(block.step)); }

int qwen35_screen_level(const ScreenBlock& block, uint32_t weight) {
  const uint32_t code=(block.codes[weight/16]>>((weight%4)*8+(weight%16/4)*2))&3u;
  return int(code)*2-3;
}

Status qwen35_screen_scores(std::span<const uint8_t> raw, std::span<const float> x, std::span<float> output) {
  if (x.empty() || x.size()%32 || output.empty() || raw.size()!=output.size()*(x.size()/32*34))
    return failure("screen: rows must be whole Q8_0 blocks");
  const size_t blocks=x.size()/32;
  std::vector<float> scales(blocks);
  std::vector<int> q(x.size());
  for (size_t b=0;b<blocks;++b) {
    float peak=0.f;
    for (size_t i=0;i<32;++i) peak=std::max(peak,std::fabs(x[b*32+i]));
    scales[b]=peak/127.f;
    const float inverse=peak>0.f?127.f/peak:0.f;
    for (size_t i=0;i<32;++i)
      q[b*32+i]=int(std::nearbyint(std::clamp(x[b*32+i]*inverse,-127.f,127.f)));
  }
  std::vector<float> row(x.size());
  for (size_t r=0;r<output.size();++r) {
    ZERO_CHECK(q8_decode_row(raw.subspan(r*blocks*34,blocks*34),row));
    float sum=0.f;
    for (size_t b=0;b<blocks;++b) {
      const auto block=qwen35_screen_fit(std::span<const float,32>(row.data()+b*32,32));
      int dot=0;
      for (uint32_t i=0;i<32;++i) dot+=qwen35_screen_level(block,i)*q[b*32+i];
      sum+=float(dot)*(0.5f*qwen35_screen_step(block)*scales[b]);
    }
    output[r]=sum;
  }
  return {};
}
}

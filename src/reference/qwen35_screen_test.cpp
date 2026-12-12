// The 2-bit draft screen: fit, code layout and approximate row scores.
#include "reference/qwen35_screen.hpp"
#include "format/q8_codec.hpp"
#include "core/test_support.hpp"

#include <cmath>
#include <cstring>
#include <random>
#include <vector>

namespace {
using namespace zero;

// The four levels are exact at +-1 and +-3 half steps.
void levels_round_trip() {
  std::array<float,32> w{};
  for (uint32_t i=0;i<32;++i) w[i]=0.25f*(i%4==0?-3.f:i%4==1?-1.f:i%4==2?1.f:3.f);
  w[5]=0.75f;
  const auto block=qwen35_screen_fit(w);
  const float step=qwen35_screen_step(block);
  for (uint32_t i=0;i<32;++i) {
    const float got=0.5f*step*float(qwen35_screen_level(block,i));
    test_require(std::fabs(got-w[i])<1e-6f,"screen level round trip");
  }
}

// Weight a*4+i of a 16-weight half sits in byte i of its word, at bit 2a.
void code_layout() {
  std::array<float,32> w{};
  w.fill(-1.5f);
  w[16+2*4+3]=1.5f;
  const auto block=qwen35_screen_fit(w);
  test_require(block.codes[0]==0u,"screen low half");
  test_require(block.codes[1]==(3u<<(3*8+2*2)),"screen code position");
}

void zero_block() {
  const std::array<float,32> w{};
  const auto block=qwen35_screen_fit(w);
  test_require(qwen35_screen_step(block)==0.f,"zero screen block");
}

std::vector<uint8_t> q8_rows(std::mt19937& rng, uint32_t rows, uint32_t k) {
  std::vector<uint8_t> raw(size_t(rows)*k/32*34);
  const uint16_t half=0x3c00;  // 1.0
  for (size_t b=0;b<raw.size()/34;++b) {
    std::memcpy(raw.data()+b*34,&half,2);
    for (int i=0;i<32;++i) raw[b*34+2+i]=uint8_t(int8_t(int(rng()%255)-127));
  }
  return raw;
}

// A row aligned with the activation must outrank unrelated rows, and the
// approximate score must stay near the exact one.
void scores_rank() {
  constexpr uint32_t k=2048, rows=64, hit=37;
  std::mt19937 rng(7);
  auto raw=q8_rows(rng,rows,k);
  std::vector<float> x(k);
  std::uniform_real_distribution<float> uniform(-1.f,1.f);
  for (float& v:x) v=uniform(rng);
  for (uint32_t i=0;i<k;++i) raw[size_t(hit)*(k/32*34)+i/32*34+2+i%32]=uint8_t(int8_t(std::nearbyint(x[i]*127.f)));
  std::vector<float> scores(rows);
  test_value(qwen35_screen_scores(raw,x,scores));
  const size_t row_bytes=k/32*34;
  const float best=test_value(q8_dot_row(std::span<const uint8_t>(raw).subspan(hit*row_bytes,row_bytes),x));
  test_require(std::fabs(scores[hit]-best)<0.15f*std::fabs(best),"screen score far from exact");
  for (uint32_t r=0;r<rows;++r)
    if (r!=hit) test_require(scores[r]<scores[hit],"screen ranked an unrelated row first");
}

void rejects_shapes() {
  std::vector<float> x(33), out(1);
  std::vector<uint8_t> raw(34);
  test_require(!qwen35_screen_scores(raw,x,out),"accepted a partial block");
}
}

int main() {
  levels_round_trip(); code_layout(); zero_block(); scores_rank(); rejects_shapes();
  return 0;
}
